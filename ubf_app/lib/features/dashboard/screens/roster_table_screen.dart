import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mana/l10n/app_localizations.dart';
import '../../../core/constants/admin_scopes.dart';
import '../../../core/constants/world_countries.dart';
import '../../../core/utils/study_language.dart';
import '../../../core/utils/api_client.dart';
import '../../../core/utils/arrival_tally.dart';
import '../../../core/utils/column_widths.dart';
import '../../../core/utils/hotel_nights.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/payment_state.dart';
import '../../../core/utils/roster_sort.dart';
import '../../../core/utils/file_download.dart';
import '../../../core/utils/table_export.dart';
import '../export/flight_summary_export.dart';
import '../export/program_workbook.dart';
import '../../program/providers/program_provider.dart';
import 'participant_editor.dart';

/// 참가자 화면의 보기(2026-11). 화면 하나에서 위의 단추로 바꾼다 —
/// 대시보드 카드는 각자 맞는 보기로 연다. 순서가 곧 단추 순서다.
enum RosterView { all, arrival, departure, payments, meals }

// 카드의 숫자만으로는 아무것도 못 한다. 두 번 누르면 그 숫자가 누구인지
// 표로 보이고, 그대로 PDF·엑셀로 내보내 나눌 수 있다.
//
// 화면 하나가 여섯 카드를 모두 맡는다. 카드마다 화면을 만들면 열 개 중
// 하나만 고치는 일이 반드시 생긴다.
class RosterTableScreen extends ConsumerStatefulWidget {
  final String programId;
  final RosterView view;

  const RosterTableScreen({
    super.key,
    required this.programId,
    required this.view,
  });

  @override
  ConsumerState<RosterTableScreen> createState() => _RosterTableScreenState();
}

class _RosterTableScreenState extends ConsumerState<RosterTableScreen> {
  bool _busy = false;

  /// 지금 보기. 카드에서 받은 것으로 시작해 위의 단추로 바뀐다.
  late RosterView _view = widget.view;

  bool get _isFlight =>
      _view == RosterView.arrival || _view == RosterView.departure;

  FlightLeg get _leg =>
      _view == RosterView.departure ? FlightLeg.departure : FlightLeg.arrival;

  /// 보기를 바꾼다. 나라·성별·나이·이름 거르기는 그대로 둔다 — "브라질
  /// 사람들의 도착" 을 보려고 넘어가는 것이다. 공항·날은 도착과 출발이
  /// 서로 달라 푼다. 줄 세우기도 칸이 달라지므로 처음으로.
  void _switchView(RosterView v) {
    if (v == _view) return;
    setState(() {
      _view = v;
      _pickedAirports.clear();
      _pickedDays.clear();
      _sortCol = null;
      _sortAsc = true;
      _widths = ColumnWidths();
    });
    _loadWidths();
  }

  /// 내보내는 파일의 이름 — 어느 보기인지가 드러나야 한다.
  String _title(AppLocalizations l10n) => switch (_view) {
    RosterView.all => l10n.tblAllAttendees,
    RosterView.meals => l10n.dashStatFoodRestriction,
    RosterView.payments => l10n.tblPayments,
    RosterView.arrival => l10n.dashStatArrival,
    RosterView.departure => l10n.xlsSheetDeparture,
  };

  String _viewLabel(AppLocalizations l10n, RosterView v) => switch (v) {
    RosterView.all => l10n.rosterViewAll,
    RosterView.arrival => l10n.rosterViewArrival,
    RosterView.departure => l10n.rosterViewDeparture,
    RosterView.payments => l10n.rosterViewPayments,
    RosterView.meals => l10n.rosterViewMeals,
  };

  // ── 칩으로 거르기 ────────────────────────────────────────
  //
  // 옆의 셈이 그대로 단추다. 담당자가 "아르헨티나에서 오는 20대" 를 보려면
  // 지금까지 표를 눈으로 훑어야 했다.
  //
  // 한 묶음 안에서 여럿을 고르면 **또는**(아르헨티나 또는 브라질),
  // 묶음끼리는 **그리고**(아르헨티나이면서 20대) 다. 말로 읽으면
  // 그렇게 읽히기 때문이다.
  final _pickedCountries = <String>{};
  final _pickedGenders = <String>{};
  final _pickedBands = <String>{};
  // 공부 언어 — 표의 「공부 언어」 칸에 보이는 그대로(2026-12).
  final _pickedLangs = <String>{};
  // 도착 비행 표에서만 — 공항, 도착 날.
  final _pickedAirports = <String>{};
  final _pickedDays = <String>{};

  bool get _filtering =>
      _pickedCountries.isNotEmpty ||
      _pickedGenders.isNotEmpty ||
      _pickedBands.isNotEmpty ||
      _pickedLangs.isNotEmpty ||
      _pickedAirports.isNotEmpty ||
      _pickedDays.isNotEmpty;

  void _clearPicked() => setState(() {
    _pickedCountries.clear();
    _pickedGenders.clear();
    _pickedBands.clear();
    _pickedLangs.clear();
    _pickedAirports.clear();
    _pickedDays.clear();
  });

  void _toggle(Set<String> set, String key) {
    setState(() => set.contains(key) ? set.remove(key) : set.add(key));
  }

  /// 고른 것에 걸리는 줄인가.
  ///
  /// [skip] 은 그 묶음의 조건을 빼고 본다 — 칩에 적을 수를 셀 때 쓴다.
  /// 자기 자신까지 걸러 세면 안 고른 칩이 모두 0이 되어 더 고를 수가 없다.
  ///
  /// 나라·성별·나이는 **사람** 단위로 본다 — 함께 오는 동반자 가운데
  /// 한 사람이라도 걸리면 그 줄을 남긴다. "여성" 을 골랐는데 아내와 함께
  /// 오는 남편의 줄이 빠지면 그 아내가 표에서 사라진다.
  bool _matches(Map<String, dynamic> r, {String? skip}) {
    if (_isFlight && skip != 'airport' && _pickedAirports.isNotEmpty) {
      if (!_pickedAirports.contains(legAirportKey(r, _leg))) return false;
    }
    if (_isFlight && skip != 'day' && _pickedDays.isNotEmpty) {
      if (!_pickedDays.contains(legDayKey(r, _leg))) return false;
    }
    return _persons(r).any((p) => _personHit(p, skip: skip));
  }

  /// 한 사람이 나라·성별·나이 조건에 걸리는가.
  bool _personHit(Map<String, dynamic> p, {String? skip}) {
    if (skip != 'country' && _pickedCountries.isNotEmpty) {
      final c = WorldCountries.display(p['country'] as String?) ?? '';
      if (!_pickedCountries.contains(c)) return false;
    }
    if (skip != 'gender' && _pickedGenders.isNotEmpty) {
      if (!_pickedGenders.contains(_genderKey(p))) return false;
    }
    if (skip != 'band' && _pickedBands.isNotEmpty) {
      if (!_pickedBands.contains(_bandKey(p))) return false;
    }
    if (skip != 'lang' && _pickedLangs.isNotEmpty) {
      if (!_pickedLangs.contains(_langKey(p))) return false;
    }
    return true;
  }

  /// 걸린 줄들에서 조건에 맞는 **사람들**. 셈은 이것으로 한다.
  List<Map<String, dynamic>> _hitPersons(
    Iterable<Map<String, dynamic>> rows, {
    String? skip,
  }) => [
    for (final r in rows)
      ..._persons(r).where((p) => _personHit(p, skip: skip)),
  ];

  // ── 한 사람 한 줄 ────────────────────────────────────────
  //
  // 한 사람이 가족을 함께 등록하면 예전에는 한 줄에 "OO와 함께" 로 붙었다.
  // 명단을 셀 때 줄 수와 사람 수가 달라 헷갈렸다(2026-12). 이제 전체·도착·
  // 출발 표에서는 동반자도 자기 줄을 갖는다 — 등록한 사람 바로 아래에.
  //
  // 입금·식사 표는 등록 단위 그대로 둔다. 돈은 등록한 사람이 내고, 식사
  // 제한도 등록서 한 장에 적혀 있다.

  /// 동반자 줄이 등록한 사람(원래 등록)을 가리키는 열쇠.
  static const _parentKey = '_companionOf';

  bool get _perPerson => _view == RosterView.all || _isFlight;

  /// 이 동반자가 자기 줄을 갖는가. 따로 등록했거나 자기 계정으로도
  /// 등록한 사람은 자기 등록 줄이 이미 있다(두 번 나오면 두 번 센다).
  /// 비행 표에서는 다른 편으로 오는 사람도 뺀다 — 그 사람의 공항·날짜는
  /// 이 줄의 것이 아니다(arrivalHeads 와 같은 규칙).
  bool _ownLine(Object? c) =>
      _perPerson &&
      c is Map &&
      c['registersSeparately'] != true &&
      c['hasOwnRegistration'] != true &&
      !(_isFlight && c['sameFlightAsPrimary'] == false);

  /// 등록 하나를 사람마다 한 줄로 편다. 동반자 줄은 등록의 나머지
  /// (나라·지부·항공편·마중)를 그대로 물려받고 이름·성별·나이만 자기 것이다.
  List<Map<String, dynamic>> _lineOf(Map<String, dynamic> r) => [
    r,
    for (final c in (r['companions'] as List?) ?? const [])
      if (_ownLine(c))
        {
          ...r,
          'real_name': (c as Map)['name'],
          'bible_name': null,
          'account_name': null,
          'gender': c['gender'],
          'age': c['age'],
          'phone': null,
          'companions': const [],
          // 분반·숙소는 동반자마다 다르다 — 서버가 동반자에 따로 적어 준다.
          'study_group_name': c['studyGroupName'],
          'room_name': c['roomName'],
          _parentKey: r,
        },
  ];

  /// 표에 그릴 줄들. 나이·성별을 골랐으면 맞는 사람의 줄만 남긴다.
  List<Map<String, dynamic>> _lines(Iterable<Map<String, dynamic>> data) => [
    for (final r in data)
      ..._lineOf(r).where((p) => !_perPerson || _personHit(p)),
  ];

  /// 줄이 가리키는 등록. 고치기·입금·취소는 등록에 대고 한다.
  Map<String, dynamic> _src(Map<String, dynamic> line) =>
      (line[_parentKey] as Map<String, dynamic>?) ?? line;

  // ── 이름으로 찾기 ────────────────────────────────────────
  //
  // 사람이 늘면 칩만으로는 한 사람을 못 짚는다. 세례명·본명·계정 이름을
  // 한꺼번에 본다 — 담당자가 기억하는 이름이 셋 중 무엇일지 모른다.
  final _nameCtl = TextEditingController();
  String _nameQuery = '';

  bool _nameHit(Map<String, dynamic> r) {
    if (_nameQuery.isEmpty) return true;
    final hay = [
      r['real_name'],
      r['bible_name'],
      r['account_name'],
      r['branch'],
    ].map((v) => '${v ?? ''}').join(' ').toLowerCase();
    return hay.contains(_nameQuery);
  }

  // ── 칼럼으로 줄 세우기 ───────────────────────────────────
  //
  // 기본은 나라 다음 이름이다 — 예전부터 그랬고, 아무것도 안 눌렀을 때
  // 순서가 흔들리면 담당자가 매번 다시 훑어야 한다.
  int? _sortCol;
  bool _sortAsc = true;

  // ── 칸 폭 ────────────────────────────────────────────────
  //
  // 머리글 오른쪽 끝을 끌어 넓히고 줄인다. 이름이 긴 사람, 비행 편이 긴
  // 줄이 잘려 보이는데 고칠 길이 없었다. 바꾼 폭은 이 기기에 기억한다 —
  // 볼 때마다 다시 맞추게 할 수는 없다. 보기마다 따로다(칸이 다르다).
  ColumnWidths _widths = ColumnWidths();
  String get _widthsKey => 'roster_col_widths_${_view.name}';

  @override
  void initState() {
    super.initState();
    _loadWidths();
  }

  Future<void> _loadWidths() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final w = ColumnWidths.decode(prefs.getString(_widthsKey));
      if (mounted) setState(() => _widths = w);
    } catch (_) {
      // 못 읽으면 기본 폭으로 둔다.
    }
  }

  Future<void> _saveWidths() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_widthsKey, _widths.encode());
    } catch (_) {}
  }

  void _sortBy(int col) {
    setState(() {
      if (_sortCol == col) {
        // 같은 칸을 다시 누르면 뒤집고, 한 번 더 누르면 기본으로 돌아온다.
        if (_sortAsc) {
          _sortAsc = false;
        } else {
          _sortCol = null;
          _sortAsc = true;
        }
      } else {
        _sortCol = col;
        _sortAsc = true;
      }
    });
  }

  void _sortRows(
    List<Map<String, dynamic>> data,
    AppLocalizations l10n,
    Currency currency,
  ) {
    // 아무것도 안 눌렀으면 예전 그대로 나라 다음 이름이다. 기본 순서가
    // 흔들리면 담당자가 매번 다시 훑어야 한다.
    if (_sortCol == null || _sortCol == 0) {
      data.sort(
        (a, b) => '${a['country'] ?? ''}${a['real_name'] ?? ''}'.compareTo(
          '${b['country'] ?? ''}${b['real_name'] ?? ''}',
        ),
      );
      return;
    }
    final cols = _columns(l10n);
    final key = _sortCol! < cols.length ? cols[_sortCol!].sortKey : null;
    if (key == null) return;
    data.sort((a, b) => compareRosterKeys(key(a), key(b), ascending: _sortAsc));
  }

  /// 이 줄이 "끝난" 줄인가. 크림색을 입힐지 정한다.
  bool _done(Map<String, dynamic> r) => switch (_view) {
    RosterView.payments => (r['payment'] as Map?)?['status'] == 'confirmed',
    _ => r['submitted'] == true,
  };

  bool _keep(
    Map<String, dynamic> r,
    String? host,
    Set<Object?> mealIds, [
    RosterView? view,
  ]) => switch (view ?? _view) {
    RosterView.all => true,
    // 식사 제한이 있는 사람인지는 서버가 정한다(has_food_restriction, 027).
    // 낱말 목록('없음'/'none'/'ninguno'…)을 앱에도 두었더니 언어를 더할 때
    // 한쪽만 늘어나 카드와 표가 어긋났다. 서버가 준 명단의 id 로 고른다 —
    // 그래야 이 보기에서도 고치기·취소가 된다(예전 식사 표는 id 가 없었다).
    RosterView.meals => mealIds.contains(r['id']),
    // 입금 현황은 전원을 보여 준다 — 아직 낸 적이 없는 사람이야말로
    // 담당자가 봐야 할 줄이다.
    RosterView.payments => true,
    // 주최국 사람은 마중이 필요 없다 — 표에서도 셈에서도 뺀다(2026-11).
    RosterView.arrival => legRow(r, host, FlightLeg.arrival),
    RosterView.departure => legRow(r, host, FlightLeg.departure),
  };

  /// 표의 칸들 — 머리글과 그 칸의 줄 세우기 값을 **한 줄에 함께** 둔다.
  ///
  /// 예전에는 줄 세우기 값을 칸 번호로 따로 골랐다. 전체 명단에 전화번호
  /// 칸(068)이 끼어들면서 번호가 하나씩 밀렸는데 그쪽은 그대로여서,
  /// 전화번호를 누르면 상태로, 상태를 누르면 입금으로 섰고 입금은 아예
  /// 안 섰다. 붙여 두면 칸을 넣고 빼도 어긋날 수가 없다.
  ///
  /// **표에 적힌 글자가 아니라 원래 값으로 견준다.** 나이를 글자로 보면
  /// "9" 가 "41" 보다 뒤로 가고, 담당자는 화면이 고장 났다고 여긴다.
  /// 실제 계산은 core/utils/roster_sort.dart 에 있다.
  ///
  /// sortKey 가 null 이면 그 칸으로는 세우지 않는다(번호).
  /// id 와 width 는 칸 폭 조절에 쓴다. id 는 저장 열쇠라 바꾸지 말 것 —
  /// 바꾸면 담당자가 맞춰 둔 폭이 사라진다.
  List<
    ({
      String id,
      double width,
      String header,
      String Function(Map<String, dynamic>)? sortKey,
    })
  >
  _columns(AppLocalizations l10n) => [
    (id: 'no', width: 64, header: l10n.expColNo, sortKey: null),
    (
      id: 'name',
      width: 260,
      header: l10n.summaryRealName,
      sortKey: rosterNameKey,
    ),
    (
      id: 'country',
      width: 140,
      header: l10n.summaryCountry,
      sortKey: rosterCountryKey,
    ),
    (
      id: 'branch',
      width: 160,
      header: l10n.summaryBranch,
      sortKey: rosterBranchKey,
    ),
    // 도착·출발 표에서는 성별/나이와 인원을 항공편 뒤로 보낸다(2026-12).
    // 담당자가 그 표에서 먼저 보는 것은 누가(이름·나라·지부) 어느 편으로
    // 오는가이다.
    if (!_isFlight) _genderAgeCol(l10n),
    // 전화번호(068). 픽업·배차에서 사람을 찾을 때 쓴다. 전체 명단에만 둔다 —
    // 다른 보기는 각자 볼 것이 따로 있고, 칸을 늘리면 그것이 좁아진다.
    if (_view == RosterView.all)
      (id: 'phone', width: 170, header: l10n.regPhone, sortKey: rosterPhoneKey),
    // 말씀 공부 언어(2026-12). 분반을 짤 때 가장 먼저 맞춰 보는 것이다.
    // 여럿 고른 사람은 주 언어가 앞이고, 정렬도 주 언어로 한다.
    if (_view == RosterView.all)
      (
        id: 'studyLang',
        width: 160,
        header: l10n.colStudyLang,
        sortKey: (r) => studyLanguagesLabel(r['study_languages']).toLowerCase(),
      ),
    // 분반·숙소(2026-12). 배정 화면에 가지 않고도 누가 몇 조, 몇 호인지
    // 명단에서 본다. 아직 안 정한 사람이 맨 뒤로 가도록 빈 값을 뒤에 둔다.
    if (_view == RosterView.all) ...[
      (
        id: 'studyGroup',
        width: 130,
        header: l10n.colStudyGroup,
        sortKey: (r) => _placementKey(r['study_group_name']),
      ),
      (
        id: 'room',
        width: 120,
        header: l10n.colRoom,
        sortKey: (r) => _placementKey(r['room_name']),
      ),
    ],
    // 도착·출발 표의 항공편은 날짜 · 시각 · 편명 세 칸으로 나눈다(2026-12).
    // 한 칸에 몰아 두면 날짜끼리, 시각끼리 훑어 내려갈 수가 없다.
    if (_isFlight) ...[
      (
        id: 'legDate',
        width: 130,
        header: _leg == FlightLeg.departure ? l10n.colDepDate : l10n.colArrDate,
        sortKey: (r) => _legWhen(r),
      ),
      (
        id: 'legTime',
        width: 110,
        header: _leg == FlightLeg.departure ? l10n.colDepTime : l10n.colArrTime,
        // 시각을 모르는 사람(자정)은 맨 뒤로 — 채워야 할 사람이 모인다.
        sortKey: (r) {
          final t = _legTime(r);
          return t.isEmpty ? '99:99' : t;
        },
      ),
      (
        id: 'flight',
        width: 180,
        header: l10n.colFlightNo,
        sortKey: (r) =>
            '${(r[_leg.flightKey] as Map?)?['flight_no'] ?? ''}'.toUpperCase(),
      ),
    ],
    if (!_isFlight)
      switch (_view) {
        RosterView.meals => (
          id: 'meals',
          width: 320,
          header: l10n.mealsRestriction,
          sortKey: (r) => '${r['food_requirements'] ?? ''}'.toLowerCase(),
        ),
        RosterView.payments => (
          id: 'payment',
          width: 220,
          header: l10n.colPayment,
          sortKey: rosterPayKey,
        ),
        _ => (
          id: 'status',
          width: 100,
          header: l10n.colStatus,
          sortKey: (r) => _done(r) ? '0' : '1',
        ),
      },
    if (_isFlight) _genderAgeCol(l10n),
    // 인원 칸은 없앴다(2026-12). 이제 한 줄이 한 사람이라 늘 1 이다.
    // 도착 표는 맞이·픽업·수양회 이전 숙소(086·087), 출발 표는 수양회 이후
    // 숙소·공항까지·특이사항(087·088) — 담당자가 칸을 눌러 그 자리에서 적는다.
    // 아직 안 정한 사람이 위로 모이게 빈 값을 앞에 둔다.
    if (_isFlight)
      for (final f in _careFieldsFor(_leg))
        (
          id: f.col,
          width: 170,
          header: f.header(l10n),
          sortKey: (r) => '${_src(r)[f.col] ?? ''}'.toLowerCase(),
        ),
    // 숙박비는 참가비와 섞지 않는다 — 호텔에 따로 내는 돈이라
    // 합계에 더해 두면 담당자가 받을 금액을 잘못 세게 된다.
    if (_view == RosterView.payments)
      (id: 'hotel', width: 140, header: l10n.colHotel, sortKey: rosterHotelKey),
    // 전체 명단에서는 입금도 한 칸으로 본다. 돈은 담당자가 가장 자주
    // 확인하는 것인데 지금까지 다른 표로 넘어가야 보였다.
    if (_view == RosterView.all)
      (
        id: 'payment',
        width: 220,
        header: l10n.colPayment,
        sortKey: rosterPayKey,
      ),
  ];

  ({
    String id,
    double width,
    String header,
    String Function(Map<String, dynamic>)? sortKey,
  })
  _genderAgeCol(AppLocalizations l10n) => (
    id: 'genderAge',
    width: 120,
    header: l10n.colGenderAge,
    sortKey: rosterAgeKey,
  );

  /// 이 표의 항공편 예정 시각 원문 앞 16 글자(`2027-01-21T10:40`).
  /// 시간대로 바꾸지 않는다 — 공항 현지 시각 그대로 적혀 있다.
  String _legWhen(Map<String, dynamic> r) {
    final w = '${(r[_leg.flightKey] as Map?)?[_leg.timeField] ?? ''}';
    return w.length >= 16 ? w.substring(0, 16) : '';
  }

  /// 시:분. 자정(00:00)은 "시각을 모름" 이라 빈 값이다(FlightMoment 와 같다).
  String _legTime(Map<String, dynamic> r) {
    final w = _legWhen(r);
    if (w.isEmpty) return '';
    final t = w.substring(11, 16);
    return t == '00:00' ? '' : t;
  }

  /// 항공권을 샀는데(편명이 있다) 시각을 모르는 사람.
  ///
  /// 편명만 있으면 시각은 찾아 넣을 수 있다 — 담당자가 먼저 손볼
  /// 사람들이라 표에서 빨갛게 구별한다. 편명도 없는 사람은 아직 표를
  /// 안 산 것이니 여기 들지 않는다.
  bool _ticketNoTime(Map<String, dynamic> r) {
    if (!_isFlight || _legWhen(r).isEmpty || _legTime(r).isNotEmpty) {
      return false;
    }
    final no = '${(r[_leg.flightKey] as Map?)?['flight_no'] ?? ''}'.trim();
    return no.isNotEmpty;
  }

  /// 분반·숙소 정렬 열쇠. "10조" 가 "2조" 앞에 오지 않게 숫자를 자릿수로
  /// 맞추고, 안 정한 사람은 맨 뒤로 보낸다.
  static String _placementKey(Object? v) {
    final s = '${v ?? ''}'.trim().toLowerCase();
    if (s.isEmpty) return '\uffff';
    return s.replaceAllMapped(RegExp(r'\d+'), (m) => m[0]!.padLeft(6, '0'));
  }

  List<String> _headers(AppLocalizations l10n) => [
    for (final c in _columns(l10n)) c.header,
  ];

  List<double> get _flex => switch (_view) {
    RosterView.meals => [0.5, 2.0, 1.3, 1.3, 0.9, 3.6],
    RosterView.all => [0.5, 2.0, 1.2, 1.3, 0.9, 1.6, 1.2, 1.0, 0.9, 1.1, 1.8],
    RosterView.payments => [0.5, 2.0, 1.2, 1.3, 0.9, 1.9, 1.4],
    RosterView.arrival => [
      0.5,
      2.0,
      1.1,
      1.2,
      1.0,
      0.8,
      1.3,
      0.9,
      1.2,
      1.2,
      1.4,
    ],
    RosterView.departure => [
      0.5,
      2.0,
      1.1,
      1.2,
      1.0,
      0.8,
      1.3,
      0.9,
      1.4,
      1.2,
      1.4,
    ],
  };

  /// 아직 등록을 완료하지 않은 사람의 배경색. 어두운 화면에서도 읽혀야
  /// 하므로 밝은 노랑을 그대로 쓰지 않는다.
  static Color _unfinishedColor(ThemeData theme) =>
      theme.brightness == Brightness.dark
      ? const Color(0xFF3E3524)
      : const Color(0xFFFFF8E7);

  List<List<String>> _rows(
    AppLocalizations l10n,
    List<Map<String, dynamic>> data,
    Currency currency,
  ) {
    String genderAge(Map<String, dynamic> r) => [
      r['gender'] == 'M'
          ? l10n.genderMale
          : r['gender'] == 'F'
          ? l10n.genderFemale
          : '',
      '${r['age'] ?? ''}',
    ].where((s) => s.isNotEmpty).join(' / ');

    String last(Map<String, dynamic> r) {
      switch (_view) {
        case RosterView.meals:
          return [
            (r['food_requirements'] as String?) ?? '',
            if (r['skips_breakfast'] == true) '[${l10n.mealsSkipsBreakfast}]',
          ].where((s) => s.isNotEmpty).join('  ');
        case RosterView.arrival:
        case RosterView.departure:
          // 편명 칸: 편명 · 공항. 날짜와 시각은 따로 칸이 있다.
          final leg = _leg;
          final f = r[leg.flightKey] as Map<String, dynamic>?;
          if (f == null) return '';
          return [
            r[leg.confirmedKey] == true
                ? (f['flight_no'] ?? '')
                : l10n.expFlightEstimated,
            f[leg.airportField] ?? '',
          ].where((s) => '$s'.isNotEmpty).join(' · ');
        case RosterView.payments:
          // 낸 돈 / 낼 돈 에 상태를 붙인다. 표에는 전원이 나오므로
          // 아직 못 받은 사람이 누구인지가 한 칸에 보여야 한다.
          final amount = Money.parse((r['payment'] as Map?)?['amount']);
          final status = switch ((r['payment'] as Map?)?['status']) {
            'confirmed' => l10n.dashPayConfirmed,
            'pending' => l10n.dashPayPending,
            _ => l10n.dashPayNone,
          };
          return [
            status,
            [
              amount == null ? '' : currency.format(amount),
              currency.format(Money.parse(r['total_cost']) ?? 0),
            ].where((s) => s.isNotEmpty).join(' / '),
          ].where((s) => s.isNotEmpty).join(' · ');
        default:
          return r['submitted'] == true
              ? l10n.dashStatusDone
              : l10n.dashStatusInProgress;
      }
    }

    return [
      for (var i = 0; i < data.length; i++)
        [
          '${i + 1}',
          [
            // 이 공동체에서 서로 부르는 이름이 먼저다(049). 본명은 괄호
            // 안에 남긴다 — 여권·항공권을 맞출 때 그것이 필요하다.
            () {
              final parent = data[i][_parentKey] as Map<String, dynamic>?;
              if (parent != null) {
                // 동반자 줄. 늘 등록한 사람 바로 아래에 오므로 ↳ 로
                // 이어 보이는 것으로 충분하다 — "누구의 동반" 을 또 적으면
                // 엑셀에서 이름 뒤에 붙어 읽기만 어렵다(2026-12).
                return '↳ ${data[i]['real_name'] ?? ''}';
              }
              // 프리미엄 방을 고른 등록은 이름 앞에 * 를 붙인다. 방을
              // 나눌 때 이 사람들부터 챙겨야 해서, 표를 훑으면서 보여야
              // 한다. 등록에 붙은 선택이라 동반자 줄에는 붙이지 않는다.
              final star = data[i]['fee_tier'] == 'premium' ? '* ' : '';
              return '$star${_regName(l10n, data[i])}';
            }(),
            // 동반자 이름을 이름 칸에 붙인다(069). 누가 혼자 오고 누가
            // 가족과 오는지가 표를 훑으면서 보여야 한다. 자기 줄이 있는
            // 동반자는 붙이지 않는다 — 바로 아래 줄에 있다.
            //
            // 등록 못 하는 동반자에게는 나이를 적는다 — 아기인지 아이인지에
            // 따라 방과 식사에서 할 일이 달라진다.
            () {
              final cs = [
                for (final c in data[i]['companions'] as List? ?? const [])
                  if (!_ownLine(c)) c,
              ];
              if (cs.isEmpty) return '';
              final names = cs
                  .map((c) {
                    final m = c as Map;
                    final age = m['age'];
                    return m['registersSeparately'] == false && age != null
                        ? '${m['name']} ($age)'
                        : '${m['name']}';
                  })
                  .join(', ');
              return '\n${l10n.rosterWithCompanion(names)}';
            }(),
          ].join(' '),
          WorldCountries.display(data[i]['country'] as String?) ?? '',
          '${data[i]['branch'] ?? ''}',
          // 칸 순서는 _columns 와 같아야 한다 — 도착·출발 표는 항공편이 먼저다.
          if (!_isFlight) genderAge(data[i]),
          if (_view == RosterView.all) '${data[i]['phone'] ?? ''}',
          if (_view == RosterView.all)
            studyLanguagesLabel(data[i]['study_languages']),
          if (_view == RosterView.all) ...[
            '${data[i]['study_group_name'] ?? ''}',
            '${data[i]['room_name'] ?? ''}',
          ],
          if (_isFlight) ...[
            () {
              final w = _legWhen(data[i]);
              return w.isEmpty ? '' : w.substring(0, 10);
            }(),
            // 날짜는 있는데 시각을 모르면 그렇다고 적는다 — 빈 칸이면
            // 아직 안 본 것인지 모르는 것인지 구별이 안 된다.
            () {
              if (_legWhen(data[i]).isEmpty) return '';
              final t = _legTime(data[i]);
              return t.isEmpty ? l10n.rtTimeUnknown : t;
            }(),
          ],
          last(data[i]),
          if (_isFlight) genderAge(data[i]),
          if (_isFlight)
            for (final f in _careFieldsFor(_leg))
              '${_src(data[i])[f.col] ?? ''}',
          if (_view == RosterView.all) _payCell(l10n, data[i], currency),
          if (_view == RosterView.payments) _hotelCell(l10n, data[i], currency),
        ],
    ];
  }

  /// 등록한 사람의 이름 칸.
  ///
  /// 이 공동체에서 서로 부르는 이름이 먼저다(049). 본명은 괄호 안에
  /// 남긴다 — 여권·항공권을 맞출 때 그것이 필요하다.
  String _regName(AppLocalizations l10n, Map<String, dynamic> r) {
    final bible = '${r['bible_name'] ?? ''}'.trim();
    final legal = '${r['real_name'] ?? ''}'.trim();
    // 적을 것이 없어 '-' 만 넣어 둔 사람이 있다.
    final hasBible = bible
        .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '')
        .isNotEmpty;
    if (!hasBible && legal.isEmpty) {
      // 이름을 안 적고 제출한 사람(055). 빈 줄로 두면 담당자가 누구인지
      // 알 수 없어 물어볼 수조차 없다. 로그인한 계정 이름을 대신 보이되,
      // 본인이 적은 것이 아님을 밝힌다.
      final account = '${r['account_name'] ?? ''}'.trim();
      return account.isEmpty
          ? l10n.rosterNoName
          : l10n.rosterAccountName(account);
    }
    if (!hasBible) return legal;
    if (legal.isEmpty) return bible;
    return '$bible ($legal)';
  }

  /// 맞이·픽업·수양회 이후 숙소·공항까지·특이사항 한 칸을 저장한다(086~088).
  ///
  /// 표를 다시 받아 오지 않고 들고 있는 등록에 바로 적는다 — 다시 받으면
  /// 표가 처음부터 다시 그려져 다음 칸으로 넘어가던 손이 끊긴다.
  /// 동반자 줄에서 적어도 등록한 사람의 것에 적힌다(함께 도착한다).
  Future<bool> _saveCare(
    Map<String, dynamic> line,
    _CareField f,
    String value,
  ) async {
    final reg = _src(line);
    final l10n = AppLocalizations.of(context)!;
    try {
      await ApiClient.updateArrivalCare(
        widget.programId,
        reg['id'] as String,
        greeter: f.api == 'greeter' ? value : null,
        pickupBy: f.api == 'pickupBy' ? value : null,
        lodging: f.api == 'lodging' ? value : null,
        afterLodging: f.api == 'afterLodging' ? value : null,
        departureDriver: f.api == 'departureDriver' ? value : null,
        departureNote: f.api == 'departureNote' ? value : null,
      );
      final t = value.trim();
      setState(() => reg[f.col] = t.isEmpty ? null : t);
      return true;
    } on ApiException catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.careSaveFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  /// 한 사람의 공부 언어를 바꾼다(2027-01).
  ///
  /// _saveCare 와 같이 표를 다시 받지 않고 들고 있는 등록에 바로 적는다.
  /// 동반자는 등록한 사람의 언어를 따르므로 그 줄들도 함께 바뀐다.
  Future<void> _saveStudyLang(Map<String, dynamic> line, String code) async {
    final reg = _src(line);
    try {
      await ApiClient.updateRegistrationAdmin(
        widget.programId,
        reg['id'] as String,
        profile: {'studyLanguage': code},
      );
      if (mounted) setState(() => reg['study_languages'] = [code]);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// 숙박비 한 칸: "3박 · 300".
  ///
  /// 수양회 기간 안에만 머무는 사람은 낼 것이 없으므로 빈 칸으로 둔다 —
  /// 0 을 적어 두면 아직 안 센 것인지 낼 것이 없는 것인지 알 수 없다.
  String _hotelCell(
    AppLocalizations l10n,
    Map<String, dynamic> r,
    Currency currency,
  ) {
    final before = (r['hotel_nights_before'] as num?)?.toInt() ?? 0;
    final after = (r['hotel_nights_after'] as num?)?.toInt() ?? 0;
    // 스스로 해결하는 밤(074·075)은 방을 잡을 밤에서 빼고, 따로 적는다.
    // 빼기만 하면 그 사람이 더 머문다는 사실이 표에서 사라진다.
    final selfBefore = r['hotel_before_self'] == true && before > 0;
    final selfAfter = r['hotel_after_self'] == true && after > 0;
    final nights = chargeableHotelNights(
      before: before,
      after: after,
      beforeSelf: selfBefore,
      afterSelf: selfAfter,
    );
    if (nights <= 0 && !selfBefore && !selfAfter) return '';
    final cost = Money.parse(r['hotel_cost']) ?? 0;
    return [
      if (nights > 0) l10n.rosterHotelNights(nights),
      if (selfBefore) l10n.rosterHotelBeforeSelf(before),
      if (selfAfter) l10n.rosterHotelAfterSelf(after),
      // 호텔 등급을 아직 안 고른 사람은 박수만 나온다. 값을 모르는 것을
      // 0 원으로 적으면 낼 것이 없다는 뜻이 되어 버린다.
      if (cost > 0) currency.format(cost),
    ].join(' · ');
  }

  /// 입금 한 칸: "부분납금 · 50 / 200".
  ///
  /// 상태만 적으면 얼마가 남았는지 모르고, 금액만 적으면 확인 전인지
  /// 아닌지를 모른다.
  String _payCell(
    AppLocalizations l10n,
    Map<String, dynamic> r,
    Currency currency,
  ) {
    final pay = (r['payment'] as Map?) ?? const {};
    final due = Money.parse(r['amount_due']) ?? 0;
    final paid = Money.parse(pay['amount']) ?? 0;
    final state = payStateOf(
      due: due,
      paid: paid,
      status: pay['status'] as String?,
    );
    return [
      payStateLabel(l10n, state),
      if (due > 0) '${currency.format(paid)} / ${currency.format(due)}',
    ].join(' · ');
  }

  /// 한 사람의 등록 완료 여부와 입금을 그 자리에서 고친다.
  ///
  /// 현금을 현장에서 받는 수양회가 대부분이고, 그때는 등록자가 올릴
  /// 영수증도 없다. 담당자가 직접 적을 수 있어야 한다 — 이것이 없어서
  /// 입금은 등록자가 올린 것을 승인/반려하는 길뿐이었다.
  Future<void> _editPerson(Map<String, dynamic> reg, Currency currency) async {
    final l10n = AppLocalizations.of(context)!;
    final pay = (reg['payment'] as Map?) ?? const {};
    var submitted = reg['submitted'] == true;
    // 상태는 셋이다: 아직 없음 · 받을 예정 · 받았음.
    var status = switch (pay['status']) {
      'confirmed' => 'confirmed',
      'pending' => 'pending',
      _ => 'none',
    };
    // 낼 돈이 아직 없으면 등록서에서 계산된 금액을 넣어 준다 — 담당자가
    // 매번 옮겨 적을 이유가 없다.
    final due = Money.parse(reg['amount_due']) ?? 0;
    // **받은 금액**이다. 예전에는 여기에 낼 돈을 넣어 두어, 부분 납부를
    // 적을 방법이 아예 없었다.
    final amountCtrl = TextEditingController(
      text: (Money.parse(pay['amount']) ?? 0).toStringAsFixed(0),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('${reg['real_name'] ?? ''}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: submitted,
                onChanged: (v) => setLocal(() => submitted = v),
                title: Text(l10n.dashStatSubmitted),
                subtitle: Text(
                  l10n.tblSubmittedHint,
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
              const Divider(),
              // 낼 돈은 등록서가 정한다. 여기서 고치는 것이 아니다 —
              // 고친다면 그것은 할인이고, 할인은 따로 판단한다.
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${l10n.tblAmountDue}  ${currency.format(due)}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setLocal(() {}),
                decoration: InputDecoration(
                  labelText: l10n.tblAmountPaid,
                  prefixText: '${currency.symbol} ',
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [
                  for (final o in [
                    (key: 'none', label: l10n.dashPayNone),
                    (key: 'pending', label: l10n.payPending),
                    (key: 'confirmed', label: l10n.dashPayConfirmed),
                  ])
                    ChoiceChip(
                      label: Text(
                        o.label,
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: status == o.key,
                      onSelected: (_) => setLocal(() => status = o.key),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // 넷 중 어디로 가는지 누르기 전에 보인다. 상태는 따로 고르는
              // 것이 아니라 **금액에서 나온다**.
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  payStateLabel(
                    l10n,
                    payStateOf(
                      due: due,
                      paid: int.tryParse(amountCtrl.text.trim()) ?? 0,
                      status: status == 'none' ? null : status,
                    ),
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          actions: [
            // 전화로 "못 갑니다" 라고만 알려 오는 사람이 많다(076).
            // 그 사람을 대신 취소하는 길이다.
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(ctx, false);
                _cancelPerson(reg);
              },
              child: Text(l10n.cancelAttend),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.actionCancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.actionSave),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;

    try {
      await ApiClient.updateRegistrationAdmin(
        widget.programId,
        reg['id'] as String,
        submitted: submitted,
        // "아직 없음" 은 입금 줄을 지운다는 뜻이다.
        payment: status == 'none'
            ? null
            : {
                'amount': int.tryParse(amountCtrl.text.trim()) ?? 0,
                'status': status,
              },
      );
      ref.invalidate(programRegistrationsProvider(widget.programId));
      ref.invalidate(programStatsProvider(widget.programId));
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// 담당자가 등록을 대신 만든다(084).
  ///
  /// 이름(과 아는 경우 이메일)만 받는다. 만들면 곧바로 편집 창을 열어
  /// 나라·지부·비행·동반자·입금을 기존 길로 채우게 한다 — 이 창에서 다
  /// 받으면 등록 규칙이 두 벌이 된다.
  Future<void> _addRegistration() async {
    final l10n = AppLocalizations.of(context)!;
    final realName = TextEditingController();
    final bibleName = TextEditingController();
    final email = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.rosterAddTitle),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.rosterAddBody,
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: realName,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.regRealName),
              ),
              TextField(
                controller: bibleName,
                decoration: InputDecoration(labelText: l10n.regBibleName),
              ),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.rosterAddEmail,
                  helperText: l10n.rosterAddEmailHint,
                  helperMaxLines: 3,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (realName.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: Text(l10n.rosterAddCreate),
          ),
        ],
      ),
    );
    final profile = {
      'realName': realName.text.trim(),
      if (bibleName.text.trim().isNotEmpty) 'bibleName': bibleName.text.trim(),
    };
    final mail = email.text.trim();
    // 컨트롤러는 따로 해제하지 않는다 — 창이 닫히는 동안에도 칸이 그것을
    // 읽어, 바로 해제하면 오류가 난다. 창과 함께 사라진다.
    if (ok != true || !mounted) return;
    await _createRegistration(profile, mail.isEmpty ? null : mail);
  }

  Future<void> _createRegistration(
    Map<String, dynamic> profile,
    String? email, {
    bool allowDuplicate = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final id = await ApiClient.createRegistrationAdmin(
        widget.programId,
        profile: profile,
        email: email,
        allowDuplicate: allowDuplicate,
      );
      _refresh();
      if (!mounted) return;
      await openParticipantById(
        context,
        ref,
        programId: widget.programId,
        registrationId: id,
        onChanged: _refresh,
      );
    } on RegistrationConflictException catch (e) {
      if (!mounted) return;
      if (e.kind == 'account') {
        // 그 사람이 이미 스스로 등록했다. 새로 만들 것이 아니라 그것을 고친다.
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.rosterAddAccountExists)),
        );
        await openParticipantById(
          context,
          ref,
          programId: widget.programId,
          registrationId: e.id,
          onChanged: _refresh,
        );
        return;
      }
      // 같은 이름. 같은 사람을 두 번 만들면 인원·참가비가 두 번 센다.
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.rosterAddDupTitle('${profile['realName']}')),
          content: Text(l10n.rosterAddDupBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.actionCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'create'),
              child: Text(l10n.rosterAddDupCreate),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, 'open'),
              child: Text(l10n.rosterAddDupOpen),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (choice == 'open') {
        await openParticipantById(
          context,
          ref,
          programId: widget.programId,
          registrationId: e.id,
          onChanged: _refresh,
        );
      } else if (choice == 'create') {
        await _createRegistration(profile, email, allowDuplicate: true);
      }
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    }
  }

  /// 한 사람을 연다 — 기본 정보 · 동반자 · 투어 · 항공·숙박.
  Future<void> _openEditor(Map<String, dynamic> reg, Currency currency) async {
    // 투어 목록·숙박 수준·참가비 등급이 여기 있다.
    final program = await ref.read(
      programByIdProvider(widget.programId).future,
    );
    if (!mounted) return;
    await showParticipantEditor(
      context,
      programId: widget.programId,
      reg: reg,
      program: program,
      currency: currency,
      onChanged: _refresh,
      onPayment: () => _editPerson(reg, currency),
    );
  }

  void _refresh() {
    ref.invalidate(programRegistrationsProvider(widget.programId));
    ref.invalidate(programStatsProvider(widget.programId));
    ref.invalidate(programCancelledProvider(widget.programId));
    ref.invalidate(programCancelLogProvider(widget.programId));
  }

  /// 담당자가 대신 참석을 취소한다(076·082). 편집 창과 같은 길.
  Future<void> _cancelPerson(Map<String, dynamic> reg) async {
    final program = ref.read(programByIdProvider(widget.programId)).valueOrNull;
    final ok = await cancelParticipantAsAdmin(
      context,
      programId: widget.programId,
      reg: reg,
      currency: Currency.of(program?['currency'] as String?),
    );
    if (ok) _refresh();
  }

  /// [summary] 가 있으면(도착·출발) 명단 앞에 셈 표들을 붙인다 — 엑셀은
  /// 시트마다, PDF 는 명단 위에.
  Future<void> _export(
    bool pdf,
    String programName,
    List<String> headers,
    List<List<String>> rows, {
    List<ExportSheet> summary = const [],
    Set<int> highlightRows = const {},
  }) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final title = '$programName · ${_title(l10n)}';
      final base = '${programName}_${_title(l10n)}';
      if (pdf) {
        await TableExport.sharePdf(
          fileBase: base,
          title: _title(l10n),
          subtitle: '$programName · ${l10n.tblCount(rows.length)}',
          headers: headers,
          rows: rows,
          columnFlex: _flex,
          listTitle: l10n.flxSheetList,
          before: [
            for (final s in summary)
              PdfSection(s.title, s.headers, [
                for (final r in s.rows) [for (final v in r) '${v ?? ''}'],
              ]),
          ],
        );
      } else if (summary.isNotEmpty) {
        final bytes = encodeWorkbook([
          ...summary,
          ExportSheet(
            l10n.flxSheetList,
            headers,
            rows,
            highlightRows: highlightRows,
          ),
        ]);
        if (bytes != null) {
          await saveBytes(
            bytes,
            '${TableExport.safeName(base)}.xlsx',
            subject: title,
          );
        }
      } else {
        await TableExport.shareExcel(
          fileBase: base,
          sheetName: _title(l10n),
          headers: headers,
          rows: rows,
        );
      }
      if (mounted) {
        // 파일이 어디로 갔는지 알려 주지 않으면 안 만들어진 줄 안다.
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(title)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.tblExportFailed('$e')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // 표의 가로·세로 스크롤. 막대를 늘 보이게 하려면 손에 쥐고 있어야 한다.
  final _hScroll = ScrollController();
  final _vScroll = ScrollController();

  @override
  void dispose() {
    _nameCtl.dispose();
    _hScroll.dispose();
    _vScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // 모든 보기가 같은 명단을 쓴다(2026-11). 보기를 바꿔도 다시 받지 않고,
    // 고치기·입금·취소가 어느 보기에서나 같은 줄로 된다.
    final regsAsync = ref.watch(programRegistrationsProvider(widget.programId));
    // "식사" 보기에 들 사람 — 판정은 서버 한 곳(has_food_restriction).
    final mealIds = <Object?>{
      for (final p
          in (ref
                      .watch(programMealsProvider(widget.programId))
                      .valueOrNull?['people']
                  as List?) ??
              const [])
        if (p is Map) p['id'],
    };
    final program = ref
        .watch(programByIdProvider(widget.programId))
        .valueOrNull;
    final programName = (program?['name'] as String?) ?? '';
    final currency = Currency.of(program?['currency'] as String?);
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.rosterTitle),
        actions: [
          // 앱을 못 쓰는 사람의 등록을 담당자가 만든다(084). 등록 분야를
          // 맡은 사람만 — 서버도 막는다.
          if (canSee(
            scopesOf(
              ref
                  .watch(programStatsProvider(widget.programId))
                  .valueOrNull?['myScopes'],
            ),
            'registration',
          ))
            IconButton(
              tooltip: l10n.rosterAddTitle,
              icon: const Icon(Icons.person_add_alt_1),
              onPressed: _addRegistration,
            ),
          IconButton(
            tooltip: l10n.cancelledListTitle,
            icon: const Icon(Icons.event_busy),
            // 환불 표시와 기록까지 있는 화면으로 간다(082).
            onPressed: () =>
                context.push('/leader/program/${widget.programId}/cancelled'),
          ),
        ],
      ),
      body: regsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.commonErrorDetail('$e'))),
        data: (raw) {
          final host = hostCountryOf(program);
          final everyone = raw.cast<Map<String, dynamic>>().toList();
          // 셈에 쓸 전체와, 걸러 낸 것을 나눠 둔다. 칩에 적을 수는 전체에서
          // 세야 한다 — 거른 것으로 세면 안 고른 칩이 0이 되어 더 고를 수가
          // 없다.
          final all = everyone.where((r) => _keep(r, host, mealIds)).toList();
          final data = all.where(_matches).where(_nameHit).toList();
          _sortRows(data, l10n, currency);
          final headers = _headers(l10n);
          // 한 사람 한 줄(2026-12). 등록 순서는 그대로 두고 동반자를 그
          // 아래에 편다.
          final lines = _lines(data);
          final rows = _rows(l10n, lines, currency);
          // 파일은 화면의 줄 세우기와 상관없이 국가 → 지부 → 이름(2026-11).
          // 도착·출발은 날짜 → 시각 순이다(2026-12).
          List<Map<String, dynamic>> exportLines() => _lines(
            _isFlight ? sortedByFlight(data, _leg) : sortedForExport(data),
          );
          List<List<String>> exportRows() =>
              _rows(l10n, exportLines(), currency);
          // 엑셀 명단에서 노랗게 칠할 줄 — AEP 로 오가는 사람(2026-12).
          // 동반자 줄은 등록한 사람의 항공편을 물려받으므로 함께 칠해진다.
          Set<int> aepRows() {
            if (!_isFlight) return const {};
            final ls = exportLines();
            return {
              for (var i = 0; i < ls.length; i++)
                if (legAirportKey(ls[i], _leg) == 'AEP') i,
            };
          }

          // 도착·출발은 왼쪽 셈(공항별·날짜별)에 날짜·시각별을 더해 함께
          // 내보낸다(2026-11). 셈은 지금 표에 남은 사람들 것이다.
          List<ExportSheet> exportSummary() => _isFlight
              ? flightSummarySheets(
                  l10n,
                  Localizations.localeOf(context).toLanguageTag(),
                  data,
                  _leg,
                )
              : const [];
          // 폰에서는 도착·출발을 한 사람 한 카드로 본다(2026-12). 넓은 표를
          // 옆으로 밀어야 맞이·픽업·숙소 칸이 보이던 것을, 카드에 위에서
          // 아래로 다 늘어놓는다. 넓은 화면은 그대로 표다.
          final table = rows.isEmpty
              ? Center(child: Text(l10n.tblEmpty))
              : (!wide && _isFlight)
              ? _flightCards(l10n, theme, lines, headers, rows, currency)
              : _table(l10n, theme, lines, headers, rows, currency);

          // 보기마다 세는 단위. 돈과 식사는 등록마다(건), 나머지는 오는
          // 사람 수 — 비행은 같은 편 동반자까지, 전체는 함께 오는 동반자까지.
          bool byRegistration(RosterView v) =>
              v == RosterView.payments || v == RosterView.meals;
          int unitCount(RosterView v, Iterable<Map<String, dynamic>> rs) =>
              switch (v) {
                RosterView.payments || RosterView.meals => rs.length,
                RosterView.arrival || RosterView.departure => rs.fold<int>(
                  0,
                  (n, r) => n + arrivalHeads(r),
                ),
                RosterView.all => _hitPersons(rs).length,
              };
          // 다른 보기의 단추에 적을 수 — 나라·성별·나이·이름 거르기는
          // 따라가고(넘어가도 유지되므로), 공항·날은 넘어가면 풀린다.
          int countFor(RosterView v) {
            // 지금 보기는 표의 줄을 그대로 센다 — 한 줄이 한 사람이다.
            if (v == _view) return _perPerson ? lines.length : data.length;
            return unitCount(
              v,
              everyone
                  .where((r) => _keep(r, host, mealIds, v))
                  .where((r) => _persons(r).any((p) => _personHit(p)))
                  .where(_nameHit),
            );
          }

          String unitText(RosterView v, int n) =>
              byRegistration(v) ? l10n.tblCount(n) : l10n.unitPeople(n);

          // 건은 등록 수, 명은 줄 수(한 사람 한 줄).
          final countLine = byRegistration(_view)
              ? l10n.tblCount(data.length)
              : '${l10n.tblCount(data.length)} · '
                    '${l10n.unitPeople(lines.length)}';
          // 비행 보기에서는 주최국 사람이 왜 없는지 적는다 — 말없이 빠지면
          // 명단이 모자란 줄 안다.
          final hostLeftOut = _isFlight && host != null
              ? everyone
                    .where((r) => r[_leg.flightKey] != null)
                    .where((r) => isHostCountry(r, host))
                    .length
              : 0;
          final note = hostLeftOut > 0
              ? l10n.rosterHostExcluded(
                  WorldCountries.display(host) ?? host!,
                  hostLeftOut,
                )
              : l10n.tblUnfinishedNote;

          // 누가 오는가 — 모든 보기에 둔다. 여기서 고른 것이 보기를 바꿔도
          // 남는다.
          final who = _WhoSummary(
            // 이름으로 찾은 것도 칩의 셈에 넣는다. 안 넣으면 "seoul" 로
            // 2명인데 칩은 Argentina 4 라고 적혀 있고, 눌러 보면 0명이 나온다.
            // 칩의 수는 사람 수다 — 함께 오는 동반자를 넣는다(2026-11).
            countBy: (skip) => _hitPersons(
              all.where((r) => _matches(r, skip: skip)).where(_nameHit),
              skip: skip,
            ),
            pickedCountries: _pickedCountries,
            pickedGenders: _pickedGenders,
            pickedBands: _pickedBands,
            pickedLangs: _pickedLangs,
            onCountry: (k) => _toggle(_pickedCountries, k),
            onGender: (k) => _toggle(_pickedGenders, k),
            onBand: (k) => _toggle(_pickedBands, k),
            onLang: (k) => _toggle(_pickedLangs, k),
            onClear: _filtering ? _clearPicked : null,
          );
          final panel = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 돈 셈은 **지금 보고 있는 사람들** 것이다. 표는 걸러 놓고
              // 셈만 전체면 두 숫자가 어긋나 어느 쪽을 믿을지 알 수 없다.
              if (_view == RosterView.all || _view == RosterView.payments) ...[
                _MoneySummary(
                  people: data,
                  heads: _hitPersons(data).length,
                  currency: currency,
                ),
                const SizedBox(height: 12),
              ],
              // 마중·배웅 차를 언제, 어느 공항으로 보낼지. 공항·날을
              // 누르면 그 사람들만 표에 남는다.
              if (_isFlight) ...[
                _ArrivalSummary(
                  leg: _leg,
                  countBy: (skip) => all
                      .where((r) => _matches(r, skip: skip))
                      .where(_nameHit)
                      .toList(),
                  shown: data,
                  pickedAirports: _pickedAirports,
                  pickedDays: _pickedDays,
                  onAirport: (k) => _toggle(_pickedAirports, k),
                  onDay: (k) => _toggle(_pickedDays, k),
                  // "전체 보기" 는 아래 한 곳에만 — 둘이면 어느 것을
                  // 눌러야 하는지 묻게 된다. 둘 다 모든 거르기를 푼다.
                  onClear: null,
                ),
                const SizedBox(height: 12),
              ],
              who,
            ],
          );

          return Column(
            children: [
              // 보기 단추(2026-11). 옆에 그 보기의 수를 적는다.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    for (final v in RosterView.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          showCheckmark: false,
                          selected: v == _view,
                          onSelected: (_) => _switchView(v),
                          label: Text(
                            '${_viewLabel(l10n, v)}  '
                            '${unitText(v, countFor(v))}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // 폰에서는 한 줄에 다 들어가지 않는다 — 찾기 칸과 내보내기
              // 단추(아이콘만)를 한 줄에, 셈을 그 아래 줄에 둔다.
              Builder(
                builder: (context) {
                  final searchField = TextField(
                    controller: _nameCtl,
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search, size: 18),
                      hintText: l10n.tblFindName,
                      suffixIcon: _nameQuery.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              tooltip: l10n.commonClear,
                              onPressed: () {
                                _nameCtl.clear();
                                setState(() => _nameQuery = '');
                              },
                            ),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) =>
                        setState(() => _nameQuery = v.trim().toLowerCase()),
                  );
                  final counts = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        countLine,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        note,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  );
                  final pdfButton = OutlinedButton.icon(
                    onPressed: _busy || rows.isEmpty
                        ? null
                        : () => _export(
                            true,
                            programName,
                            headers,
                            exportRows(),
                            summary: exportSummary(),
                          ),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: Text(l10n.tblExportPdf),
                  );
                  final excelButton = FilledButton.icon(
                    onPressed: _busy || rows.isEmpty
                        ? null
                        : () => _export(
                            false,
                            programName,
                            headers,
                            exportRows(),
                            summary: exportSummary(),
                            highlightRows: aepRows(),
                          ),
                    icon: const Icon(Icons.table_view_outlined, size: 18),
                    label: Text(l10n.tblExportExcel),
                  );
                  if (!wide) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: searchField),
                              IconButton(
                                tooltip: l10n.tblExportPdf,
                                icon: const Icon(Icons.picture_as_pdf_outlined),
                                onPressed: pdfButton.onPressed,
                              ),
                              IconButton(
                                tooltip: l10n.tblExportExcel,
                                icon: const Icon(Icons.table_view_outlined),
                                onPressed: excelButton.onPressed,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          counts,
                        ],
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        SizedBox(width: 240, child: searchField),
                        const SizedBox(width: 12),
                        Expanded(child: counts),
                        pdfButton,
                        const SizedBox(width: 8),
                        excelButton,
                      ],
                    ),
                  );
                },
              ),
              if (wide)
                // 넓은 화면에서는 왼쪽에 셈, 오른쪽에 표. 담당자가 표를
                // 훑어 세던 것을 화면이 대신 센다. 표가 비어도 왼쪽은 남긴다
                // — 거르기를 풀 곳이 거기다.
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 왼쪽은 전체의 2/9 — 예전(1/3)의 2/3 로 줄였다(2026-12).
                      // 셈은 좁아도 읽히고, 표가 넓어야 칸이 덜 잘린다.
                      Expanded(
                        flex: 2,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 8, 16),
                          child: panel,
                        ),
                      ),
                      Expanded(flex: 7, child: table),
                    ],
                  ),
                )
              else
                Expanded(child: table),
            ],
          );
        },
      ),
    );
  }

  /// 머리글 한 칸: 정렬 단추 + 오른쪽 끝의 폭 손잡이.
  ///
  /// 손잡이를 끌면 폭이 바뀌고, 두 번 누르면 기본 폭으로 돌아온다.
  /// 정렬 단추와 겹치지 않게 손잡이는 칸 안쪽 오른쪽 끝에 따로 둔다 —
  /// 끌려다가 정렬이 뒤집히면 담당자는 왜 순서가 바뀌었는지 모른다.
  Widget _headerCell(
    ThemeData theme, {
    required String id,
    required double defaultWidth,
    required double width,
    required Widget child,
  }) {
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Expanded(child: child),
          MouseRegion(
            cursor: SystemMouseCursors.resizeColumn,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // 누른 자리부터 센다. 기본값이면 끌기로 판정되기까지 움직인
              // 거리만큼 칸이 커서보다 뒤처진다.
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragUpdate: (d) =>
                  setState(() => _widths.resize(id, defaultWidth, d.delta.dx)),
              onHorizontalDragEnd: (_) => _saveWidths(),
              onDoubleTap: () {
                setState(() => _widths.reset(id));
                _saveWidths();
              },
              child: SizedBox(
                width: 14,
                height: 56,
                child: Center(
                  child: Container(
                    width: 2,
                    height: 24,
                    color: theme.colorScheme.outlineVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 표 하나. 좌우로 나눈 배치와 위아래로 쌓은 배치가 같은 것을 쓴다.
  ///
  /// 표는 가로로 넓다. 화면 밖으로 밀리면 못 읽으므로 표만 따로 가로
  /// 스크롤한다 — 화면 전체가 옆으로 밀리면 안 된다.
  /// 폰의 도착·출발 보기 — 한 사람 한 카드.
  ///
  /// 표와 같은 칸(_columns)과 같은 글(rows)을 쓴다. 칸이 하나 늘면 카드에도
  /// 저절로 늘어난다. 맞이·픽업·숙소·특이사항은 표처럼 그 자리에서 적고,
  /// 카드를 누르면 그 사람을 연다.
  Widget _flightCards(
    AppLocalizations l10n,
    ThemeData theme,
    List<Map<String, dynamic>> data,
    List<String> headers,
    List<List<String>> rows,
    Currency currency,
  ) {
    final cols = _columns(l10n);
    final nameAt = cols.indexWhere((c) => c.id == 'name');
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      itemCount: rows.length,
      itemBuilder: (context, ri) {
        final line = data[ri];
        final red = _ticketNoTime(line);
        final valueStyle = TextStyle(
          fontSize: 15,
          color: red ? Colors.red.shade700 : null,
        );
        Widget info(int ci) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 110, child: Text(headers[ci], style: labelStyle)),
              Expanded(
                child: Text(
                  rows[ri][ci],
                  style: cols[ci].id == 'legTime' && red
                      ? valueStyle.copyWith(fontWeight: FontWeight.w700)
                      : valueStyle,
                ),
              ),
            ],
          ),
        );
        Widget care(int ci, _CareField f) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(width: 110, child: Text(headers[ci], style: labelStyle)),
              Expanded(
                child: _InlineCareCell(
                  key: ValueKey('${_src(line)['id']}|${f.col}|card'),
                  value: rows[ri][ci],
                  hint: l10n.careTapToWrite,
                  onSave: (v) => _saveCare(line, f, v),
                ),
              ),
            ],
          ),
        );
        return Card(
          // 완료하지 않은 사람은 표처럼 크림색.
          color: _done(line) ? null : _unfinishedColor(theme),
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: InkWell(
            onTap: () => _openEditor(_src(line), currency),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nameAt < 0 ? '' : rows[ri][nameAt],
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: red ? Colors.red.shade700 : null,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        tooltip: l10n.peOpen,
                        onPressed: () => _openEditor(_src(line), currency),
                      ),
                    ],
                  ),
                  for (var ci = 0; ci < cols.length; ci++)
                    if (cols[ci].id == 'no' || ci == nameAt)
                      const SizedBox.shrink()
                    else if (_careOf(cols[ci].id) case final f?)
                      care(ci, f)
                    else if (rows[ri][ci].isNotEmpty)
                      info(ci),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _table(
    AppLocalizations l10n,
    ThemeData theme,
    List<Map<String, dynamic>> data,
    List<String> headers,
    List<List<String>> rows,
    Currency currency,
  ) {
    final cols = _columns(l10n);
    final sortable = [for (final c in cols) c.sortKey != null];
    final widths = [for (final c in cols) _widths.of(c.id, c.width)];
    // 취소는 "등록" 분야를 맡은 사람만 한다(서버도 막는다). 안 맡은 사람에게
    // 버튼을 보여 주면 눌러 보고 403 을 만난다.
    final canCancel = canSee(
      scopesOf(
        ref
            .watch(programStatsProvider(widget.programId))
            .valueOrNull?['myScopes'],
      ),
      'registration',
    );
    // 가로 스크롤 막대는 **늘 화면 아래쪽에 보이게** 한다(2026-11). 예전에는
    // 세로 스크롤 안에 가로 스크롤을 넣어, 가로 막대가 표 맨 끝(마지막 줄
    // 아래)에 붙어 있었다. 줄이 많으면 화면에서 영영 안 보여, 오른쪽 칸이
    // 있다는 것도, 왼쪽 고치기 칸으로 돌아오는 길도 몰랐다. 그래서 가로를
    // 바깥에, 세로를 안에 둔다 — 가로 막대가 이 상자의 바닥에 붙는다.
    // 터치패드는 두 손가락, 마우스는 Shift+휠로도 옆으로 민다.
    return Scrollbar(
      controller: _hScroll,
      thumbVisibility: true,
      trackVisibility: true,
      thickness: 10,
      // 안쪽 세로 스크롤의 알림은 이 막대가 받지 않는다.
      notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
      child: SingleChildScrollView(
        controller: _hScroll,
        scrollDirection: Axis.horizontal,
        child: Scrollbar(
          controller: _vScroll,
          child: SingleChildScrollView(
            controller: _vScroll,
            // 가로 막대에 마지막 줄이 가리지 않게.
            padding: const EdgeInsets.only(bottom: 14),
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll(
                theme.colorScheme.surfaceContainerHighest,
              ),
              // 글자를 키우면서 **줄 높이는 지금 그대로 둔다**. DataTable 의
              // 기본값과 같은 값을 손으로 박아 둔다 — 비워 두면 글자에 따라
              // 줄이 늘어나 한 화면에 보이던 사람 수가 줄어든다.
              headingRowHeight: 56,
              // 칸 폭은 각 칸이 직접 정한다(위 _widths). 칸 사이 여백까지 넓으면
              // 끌어 줄여도 표가 줄지 않는다.
              columnSpacing: 0,
              horizontalMargin: 12,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 48,
              // 머리글을 누르면 그 칸으로 줄을 세운다. DataTable 의 sortColumnIndex
              // 대신 직접 그린다 — 저 기능은 정렬을 표 안에서만 하는데, 여기서는
              // 걸러 낸 뒤에 세워야 해서 자료를 바깥에서 다룬다.
              // 줄을 누르면 그 사람을 연다. 체크 칸은 쓰지 않는다.
              showCheckboxColumn: false,
              columns: [
                // 고치기 칸은 **맨 앞**이다. 맨 뒤에 두었더니 표가 넓어 화면
                // 밖으로 밀려, 고칠 수 있다는 것 자체를 몰랐다. 내보내기에는
                // 넣지 않는다 — 인쇄된 표에 버튼 자리가 있으면 이상하다.
                const DataColumn(label: Text('')),
                for (var ci = 0; ci < headers.length; ci++)
                  DataColumn(
                    label: _headerCell(
                      theme,
                      id: cols[ci].id,
                      defaultWidth: cols[ci].width,
                      width: widths[ci],
                      child: InkWell(
                        onTap: sortable[ci] ? () => _sortBy(ci) : null,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              // 칸을 좁히면 머리글도 말줄임으로 끝난다. 넘치면
                              // 옆 칸 위로 글자가 겹친다.
                              Flexible(
                                child: Text(
                                  headers[ci],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              // 누를 수 있다는 것이 보여야 누른다. 예전에는
                              // 누르기 전에 아무 표시가 없어서, 정렬이 있는
                              // 줄 모르고 따로 만들어 달라는 요청이 왔다.
                              if (_sortCol == ci)
                                Icon(
                                  _sortAsc
                                      ? Icons.arrow_upward
                                      : Icons.arrow_downward,
                                  size: 15,
                                )
                              else if (sortable[ci])
                                Icon(
                                  Icons.unfold_more,
                                  size: 15,
                                  // 흐리게 두었더니 안 보여서 정렬이 없는 줄
                                  // 알았다. 머리글 글자보다만 옅게 한다.
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
              rows: [
                for (var ri = 0; ri < rows.length; ri++)
                  DataRow(
                    // 완료하지 않은 사람은 줄 전체를 노랗게.
                    // 크림색은 늘 "아직 안 끝난 사람". 입금 표에서는
                    // 등록 완료가 아니라 **입금** 이 기준이다.
                    color: _done(data[ri])
                        ? null
                        : WidgetStatePropertyAll(_unfinishedColor(theme)),
                    // 줄 아무 데나 누르면 그 사람을 연다 — 기본 정보·동반자·
                    // 투어·항공을 한 곳에서 고친다.
                    // 동반자 줄은 그 사람을 등록한 등록서를 연다 — 동반자는
                    // 거기서 고친다.
                    onSelectChanged: (_) =>
                        _openEditor(_src(data[ri]), currency),
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              tooltip: l10n.peOpen,
                              onPressed: () =>
                                  _openEditor(_src(data[ri]), currency),
                            ),
                            // 현장에서 현금을 받는 일이 잦다 — 입금은 한 번에.
                            // 동반자 줄에는 두지 않는다. 돈과 취소는 등록한
                            // 사람 줄에서 한다(가족 전체에 걸린다). 자리는
                            // 남겨 칸이 어긋나지 않게 한다.
                            Visibility(
                              visible: data[ri][_parentKey] == null,
                              maintainSize: true,
                              maintainAnimation: true,
                              maintainState: true,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.payments_outlined,
                                  size: 18,
                                ),
                                tooltip: l10n.pePayment,
                                onPressed: () =>
                                    _editPerson(data[ri], currency),
                              ),
                            ),
                            // "못 갑니다" 전화를 받으면 줄에서 바로 취소한다.
                            // 확인 창(인원·이유)이 먼저 뜨므로 잘못 눌러도 된다.
                            if (canCancel && data[ri][_parentKey] == null)
                              IconButton(
                                icon: Icon(
                                  Icons.event_busy,
                                  size: 18,
                                  color: Colors.red.shade700,
                                ),
                                tooltip: l10n.cancelAttend,
                                onPressed: () => _cancelPerson(data[ri]),
                              ),
                          ],
                        ),
                      ),
                      for (var ci = 0; ci < rows[ri].length; ci++)
                        // 공부 언어는 그 자리에서 골라 바꾼다(2027-01). 등록
                        // 담당만 — 서버도 막는다. 동반자 줄은 등록한 사람의
                        // 언어를 따르므로 그 줄에서 바꾼다.
                        if (cols[ci].id == 'studyLang' &&
                            canCancel &&
                            data[ri][_parentKey] == null)
                          DataCell(
                            SizedBox(
                              width: widths[ci],
                              child: _StudyLangCell(
                                key: ValueKey('${data[ri]['id']}|studyLang'),
                                codes: data[ri]['study_languages'],
                                hint: l10n.studyLangPick,
                                onPick: (code) =>
                                    _saveStudyLang(data[ri], code),
                              ),
                            ),
                          )
                        else if (_careOf(cols[ci].id) case final f?)
                          // 맞이·픽업·숙소 칸은 누르면 그 자리에서 적는다
                          // (086·087). 편집 창까지 갈 일이 아니다.
                          DataCell(
                            SizedBox(
                              width: widths[ci],
                              child: _InlineCareCell(
                                key: ValueKey(
                                  '${_src(data[ri])['id']}|${f.col}',
                                ),
                                value: rows[ri][ci],
                                hint: l10n.careTapToWrite,
                                onSave: (v) => _saveCare(data[ri], f, v),
                              ),
                            ),
                          )
                        else
                          DataCell(
                            SizedBox(
                              width: widths[ci],
                              child: Text(
                                rows[ri][ci],
                                // 줄 높이를 고정했으니 세 줄로 접히면 잘린다.
                                // 두 줄까지 두고 그 뒤는 말줄임으로 끝낸다 —
                                // 잘린 글자보다 "…" 가 낫다.
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                // 표는 샀는데 시각을 모르는 사람은 빨갛게.
                                // "시각 미정" 칸은 굵게 해 무엇이 빠졌는지 보인다.
                                style: _ticketNoTime(data[ri])
                                    ? TextStyle(
                                        fontSize: 15,
                                        color: Colors.red.shade700,
                                        fontWeight: cols[ci].id == 'legTime'
                                            ? FontWeight.w700
                                            : null,
                                      )
                                    : const TextStyle(fontSize: 15),
                              ),
                            ),
                          ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 명단 옆의 셈.
///
/// 담당자가 표를 훑으며 손으로 세던 것들이다 — 몇 명이 오려 하고, 돈을 얼마나
/// 걷었나. 표 안에 있는 값만 쓰므로 서버에 다시 묻지 않는다.
class _MoneySummary extends StatelessWidget {
  final List<Map<String, dynamic>> people;
  final Currency currency;

  /// 함께 오는 동반자까지 센 사람 수.
  final int heads;

  const _MoneySummary({
    required this.people,
    required this.heads,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    var unpaid = 0, partial = 0, paid = 0, pending = 0;
    num collected = 0;
    num due = 0;
    for (final r in people) {
      final pay = (r['payment'] as Map?) ?? const {};
      final d = Money.parse(r['amount_due']) ?? 0;
      final p = Money.parse(pay['amount']) ?? 0;
      due += d;
      // **확인된 것만 걷은 돈이다.** 확인 전 금액을 더하면 장부가 실제보다
      // 커지고, 그 숫자를 믿고 예산을 짜게 된다.
      if (pay['status'] == 'confirmed') collected += p;
      switch (payStateOf(due: d, paid: p, status: pay['status'] as String?)) {
        case PayState.unpaid:
          unpaid++;
        case PayState.partial:
          partial++;
        case PayState.paid:
          paid++;
        case PayState.pending:
          pending++;
      }
    }

    Widget line(String label, String value, {Color? color, bool big = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 13)),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: big ? 17 : 13.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 사람 수가 먼저다 — 방과 밥은 사람 수로 잡는다. 아래 입금
            // 셈은 등록(건) 단위라 둘을 함께 적는다.
            line(l10n.sumWanting, l10n.unitPeople(heads), big: true),
            Text(
              l10n.sumWantingBreakdown(people.length, heads - people.length),
              style: TextStyle(fontSize: 11.5, color: Colors.grey[700]),
            ),
            const Divider(),
            line(
              l10n.payPending,
              l10n.unitPeople(pending),
              color: Colors.orange[900],
            ),
            line(l10n.payUnpaid, l10n.unitPeople(unpaid), color: Colors.red),
            line(
              l10n.payPartial,
              l10n.unitPeople(partial),
              color: Colors.orange[800],
            ),
            line(l10n.payPaid, l10n.unitPeople(paid), color: Colors.green[700]),
            const Divider(),
            line(
              l10n.sumCollected,
              currency.format(collected),
              color: Colors.green[800],
              big: true,
            ),
            // 아직 받을 돈. 걷은 돈만 보면 다 끝난 것처럼 보인다.
            line(l10n.sumRemaining, currency.format(due - collected)),
          ],
        ),
      ),
    );
  }
}

/// 성별·나이대의 **열쇠**. 화면에 적는 말이 아니라 비교용 값이다.
///
/// 셈을 내는 쪽과 거르는 쪽이 이 값을 함께 쓴다. 두 벌로 갈라지면
/// 칩에 3명이라 적혀 있는데 눌러 보면 2명이 나온다.
/// 한 줄(등록)에 담긴 사람들 — 대표자와, 따로 등록하지 않은 동반자.
///
/// 따로 등록한 동반자는 자기 줄이 있으므로 넣지 않는다(두 번 세면 방과
/// 밥이 남는다). 함께 등록했는데 자기 계정으로도 등록한 사람
/// (hasOwnRegistration, 서버의 companion_cover.js)도 같은 까닭으로 뺀다.
/// 동반자의 나라는 적지 않으므로 대표자의 나라를 따른다.
List<Map<String, dynamic>> _persons(Map<String, dynamic> r) => [
  r,
  for (final c in (r['companions'] as List?) ?? const [])
    if (c is Map &&
        c['registersSeparately'] != true &&
        c['hasOwnRegistration'] != true)
      {
        'country': r['country'],
        'gender': c['gender'],
        'age': c['age'],
        // 동반자는 따로 고르지 않는다 — 함께 오는 사람과 같은 말로 공부한다.
        'study_languages': r['study_languages'],
      },
];

String _genderKey(Map<String, dynamic> r) => switch (r['gender']) {
  'M' => 'M',
  'F' => 'F',
  _ => '?',
};

/// 공부 언어. 여럿 고른 사람은 표에 적힌 그대로 "한국어 · Español" 로 묶는다 —
/// 첫 언어로만 세면 두 조 어디에 넣을지 아직 안 정한 사람이 숨는다.
String _langKey(Map<String, dynamic> r) =>
    studyLanguagesLabel(r['study_languages']);

String _bandKey(Map<String, dynamic> r) {
  final age = r['age'] is int
      ? r['age'] as int
      : int.tryParse('${r['age'] ?? ''}');
  // 나이를 안 적은 사람을 0살로 세면 "10세 미만" 이 부풀어 방 배정을 그르친다.
  if (age == null || age <= 0) return '?';
  // 처음부터 끝까지 10살 단위(2026-11). 예전에는 20 미만·70 이상을 한데
  // 묶어, 아이와 청소년, 70대와 80대가 갈리지 않았다.
  return '${(age ~/ 10) * 10}s';
}

/// 누가 오는가 — 나라·성별·나이·공부 언어.
///
/// 돈 옆의 빈 자리에 붙인다. 담당자가 방을 잡고 통역을 세우고 밥을 준비할 때
/// 먼저 묻는 것이 "어느 나라에서 몇 명, 남녀 몇 명, 나이대가 어떤가" 이고,
/// 지금까지는 표를 눈으로 훑어 세어야 했다.
///
/// **표 안의 값만 쓴다.** 서버에 따로 물으면 표와 어긋날 자리가 또 생긴다 —
/// 이 저장소에서 이미 두 번 겪었다(식사 제한 027·036).
class _WhoSummary extends StatelessWidget {
  /// 그 묶음의 조건을 뺀 명단. 칩에 적을 수를 여기서 센다.
  final List<Map<String, dynamic>> Function(String skip) countBy;
  final Set<String> pickedCountries;
  final Set<String> pickedGenders;
  final Set<String> pickedBands;
  final Set<String> pickedLangs;
  final void Function(String) onCountry;
  final void Function(String) onGender;
  final void Function(String) onBand;
  final void Function(String) onLang;

  /// 고른 것이 하나도 없으면 null — 그때는 단추를 감춘다.
  final VoidCallback? onClear;

  const _WhoSummary({
    required this.countBy,
    required this.pickedCountries,
    required this.pickedGenders,
    required this.pickedBands,
    required this.pickedLangs,
    required this.onCountry,
    required this.onGender,
    required this.onBand,
    required this.onLang,
    required this.onClear,
  });

  static String _bandLabel(String key, AppLocalizations l10n) => switch (key) {
    '0s' => l10n.statAgeUnder10,
    '?' => l10n.statUnknown,
    _ => () {
      final from = int.parse(key.replaceAll('s', ''));
      return l10n.statAgeDecade(from, from + 9);
    }(),
  };

  static String _genderLabel(String key, AppLocalizations l10n) =>
      switch (key) {
        'M' => l10n.genderMale,
        'F' => l10n.genderFemale,
        _ => l10n.statUnknown,
      };

  /// 한 묶음의 셈. 열쇠 → 사람 수.
  ///
  /// **고른 칩은 0명이어도 남긴다.** 다른 묶음에서 고른 것 때문에 0이 되면
  /// 그 칩이 사라지고, 그러면 눌러서 되돌릴 수가 없다 — 표는 비어 있는데
  /// 왜 비었는지도, 어떻게 풀어야 할지도 알 수 없는 자리가 된다.
  Map<String, int> _tally(
    String skip,
    String Function(Map<String, dynamic>) key,
    Set<String> picked,
  ) {
    final out = {for (final k in picked) k: 0};
    for (final r in countBy(skip)) {
      final k = key(r);
      out[k] = (out[k] ?? 0) + 1;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final byCountry = _tally(
      'country',
      (r) => WorldCountries.display(r['country'] as String?) ?? '',
      pickedCountries,
    );
    final byGender = _tally('gender', _genderKey, pickedGenders);
    final byBand = _tally('band', _bandKey, pickedBands);
    final byLang = _tally('lang', _langKey, pickedLangs);

    // 많은 나라가 위로. 같으면 이름순이라 볼 때마다 순서가 흔들리지 않는다.
    final countries = byCountry.entries.toList()
      ..sort(
        (a, b) => b.value != a.value
            ? b.value.compareTo(a.value)
            : a.key.compareTo(b.key),
      );
    // 나이대는 어린 쪽부터. 안 적은 사람은 맨 뒤.
    int rank(String k) => switch (k) {
      '?' => 999,
      _ => int.parse(k.replaceAll('s', '')),
    };
    final bands = byBand.keys.toList()
      ..sort((a, b) => rank(a).compareTo(rank(b)));
    final genders = ['M', 'F', '?'].where(byGender.containsKey).toList();
    // 언어는 많은 쪽부터, 안 고른 사람은 맨 뒤.
    final langs = byLang.entries.toList()
      ..sort((a, b) {
        if (a.key.isEmpty != b.key.isEmpty) return a.key.isEmpty ? 1 : -1;
        return b.value != a.value
            ? b.value.compareTo(a.value)
            : a.key.compareTo(b.key);
      });

    /// 누를 수 있는 칩. 고른 것은 색으로 채워 한눈에 보이게 한다.
    Widget chip(String label, int n, bool picked, VoidCallback onTap) =>
        Material(
          color: picked
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: label),
                    const TextSpan(text: '  '),
                    TextSpan(
                      text: '$n',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 12.5,
                  color: picked
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        );

    Widget group(String title, List<Widget> chips) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Colors.grey[700],
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: chips),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            group(l10n.statByCountry, [
              for (final e in countries)
                chip(
                  e.key.isEmpty ? l10n.statUnknown : e.key,
                  e.value,
                  pickedCountries.contains(e.key),
                  () => onCountry(e.key),
                ),
            ]),
            group(l10n.statByGender, [
              for (final g in genders)
                chip(
                  _genderLabel(g, l10n),
                  byGender[g]!,
                  pickedGenders.contains(g),
                  () => onGender(g),
                ),
            ]),
            group(l10n.statByAge, [
              for (final b in bands)
                chip(
                  _bandLabel(b, l10n),
                  byBand[b]!,
                  pickedBands.contains(b),
                  () => onBand(b),
                ),
            ]),
            group(l10n.statByStudyLang, [
              for (final e in langs)
                chip(
                  e.key.isEmpty ? l10n.statUnknown : e.key,
                  e.value,
                  pickedLangs.contains(e.key),
                  () => onLang(e.key),
                ),
            ]),
            // 무엇을 골라 뒀는지 잊고 "왜 사람이 몇 없지" 하는 일을 막는다.
            if (onClear != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 17),
                  label: Text(l10n.statShowAll),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 도착 비행 표 왼쪽 — 도착 인원, 공항별, 날짜별(2026-11).
///
/// 위의 합계는 **지금 표에 남은 사람들** 것이다(_MoneySummary 와 같다).
/// 공항·날의 칩은 자기 묶음의 조건을 빼고 센다 — 그래야 다른 공항,
/// 다른 날을 더 고를 수 있다.
class _ArrivalSummary extends StatelessWidget {
  /// 도착인가 출발인가. 셈은 같고 열쇠(공항·날·확정)만 다르다.
  final FlightLeg leg;
  final List<Map<String, dynamic>> Function(String skip) countBy;
  final List<Map<String, dynamic>> shown;
  final Set<String> pickedAirports;
  final Set<String> pickedDays;
  final void Function(String) onAirport;
  final void Function(String) onDay;
  final VoidCallback? onClear;

  const _ArrivalSummary({
    required this.leg,
    required this.countBy,
    required this.shown,
    required this.pickedAirports,
    required this.pickedDays,
    required this.onAirport,
    required this.onDay,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final total = ArrivalTally.of(shown, leg: leg);
    final airports = ArrivalTally.of(
      countBy('airport'),
      leg: leg,
      pickedAirports: pickedAirports,
    ).byAirport;
    final days = ArrivalTally.of(
      countBy('day'),
      pickedDays: pickedDays,
      leg: leg,
    ).byDay;

    String airportLabel(String k) => k.isEmpty ? l10n.arrSumNoAirport : k;
    String dayLabel(String k) {
      final d = DateTime.tryParse(k);
      return d == null ? l10n.arrSumNoDay : DateFormat.MMMEd(locale).format(d);
    }

    final muted = theme.colorScheme.onSurfaceVariant;
    Widget title(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        t,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Colors.grey[700],
          letterSpacing: 0.3,
        ),
      ),
    );

    Widget line(String label, String value, {Color? color, bool big = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 13)),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: big ? 17 : 13.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        );

    // 한 줄짜리 단추 — 고르면 색이 찬다. 칩보다 넓게 두어 그날의 공항
    // 나눔까지 한 줄에 읽힌다.
    Widget pickRow({
      required bool picked,
      required VoidCallback onTap,
      required String label,
      String? sub,
      required int heads,
      required int estimated,
    }) {
      final fg = picked
          ? theme.colorScheme.onPrimary
          : theme.colorScheme.onSurface;
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: picked
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: fg,
                          ),
                        ),
                        if (sub != null && sub.isNotEmpty)
                          Text(
                            sub,
                            style: TextStyle(
                              fontSize: 12,
                              color: picked ? fg : muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.unitPeople(heads),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                      if (estimated > 0)
                        Text(
                          l10n.arrSumEstShort(estimated),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: picked ? fg : Colors.orange[900],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(
                  leg == FlightLeg.departure
                      ? l10n.depSumTitle
                      : l10n.arrSumTitle,
                  l10n.unitPeople(total.heads),
                  big: true,
                ),
                Text(
                  l10n.arrSumHeadsNote,
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
                const Divider(),
                line(
                  l10n.arrSumConfirmed,
                  l10n.unitPeople(total.heads - total.estimated),
                  color: Colors.green[700],
                ),
                line(
                  l10n.arrSumEstimated,
                  l10n.unitPeople(total.estimated),
                  color: Colors.orange[900],
                ),
                if (total.otherFlight > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.arrSumOtherFlight(total.otherFlight),
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title(l10n.arrSumByAirport),
                for (final e in airports)
                  pickRow(
                    picked: pickedAirports.contains(e.key),
                    onTap: () => onAirport(e.key),
                    label: airportLabel(e.key),
                    heads: e.value.heads,
                    estimated: e.value.estimated,
                  ),
                const SizedBox(height: 8),
                title(l10n.arrSumByDay),
                for (final d in days)
                  pickRow(
                    picked: pickedDays.contains(d.day),
                    onTap: () => onDay(d.day),
                    label: dayLabel(d.day),
                    // 그날 어느 공항에 몇 명 — 차를 나눠 보낼 때 본다.
                    sub: d.airports
                        .map((a) => '${airportLabel(a.key)} ${a.value}')
                        .join(' · '),
                    heads: d.count.heads,
                    estimated: d.count.estimated,
                  ),
                if (onClear != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onClear,
                      icon: const Icon(Icons.filter_alt_off_outlined, size: 17),
                      label: Text(l10n.statShowAll),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 도착·출발 표에서 그 자리에서 적는 칸(086~088).
typedef _CareField = ({
  String col,
  String api,
  String Function(AppLocalizations) header,
});

final _CareField _afterLodgingField = (
  col: 'after_retreat_lodging',
  api: 'afterLodging',
  header: (l) => l.colAfterLodging,
);

/// 도착 표: 맞이·픽업·수양회 이전 숙소(수양회 전에 일찍 와서 묵는 곳 —
/// 086 의 arrival_lodging).
final List<_CareField> _arrivalCareFields = [
  (col: 'arrival_greeter', api: 'greeter', header: (l) => l.colGreeter),
  (col: 'arrival_pickup_by', api: 'pickupBy', header: (l) => l.colPickupBy),
  (col: 'arrival_lodging', api: 'lodging', header: (l) => l.colBeforeLodging),
];

/// 출발 표: 수양회 이후 숙소·공항까지·특이사항(087·088).
final List<_CareField> _departureCareFields = [
  _afterLodgingField,
  (
    col: 'departure_driver',
    api: 'departureDriver',
    header: (l) => l.colDepartureDriver,
  ),
  (
    col: 'departure_note',
    api: 'departureNote',
    header: (l) => l.colDepartureNote,
  ),
];

List<_CareField> _careFieldsFor(FlightLeg leg) =>
    leg == FlightLeg.departure ? _departureCareFields : _arrivalCareFields;

_CareField? _careOf(String colId) {
  for (final f in [..._arrivalCareFields, ..._departureCareFields]) {
    if (f.col == colId) return f;
  }
  return null;
}

/// 누르면 글칸이 되고, Enter 나 다른 곳을 누르면 저장한다. Esc 는 취소.
///
/// 줄을 누르면 편집 창이 열리는데, 이 칸은 그 누름을 가로챈다 — 적으려고
/// 누른 사람에게 창이 뜨면 안 된다.
/// 공부 언어 콤보 상자(2027-01).
///
/// 하나를 고른 사람은 그 언어가 골라져 있다. 여럿 고른 사람은 표에 보이던
/// 그대로("한국어 · Español")를 흐리게 보여 주고, 하나를 고르면 그것으로
/// 바뀐다 — 말씀조 규칙은 여럿 고른 사람을 조에 넣지 못한다.
class _StudyLangCell extends StatelessWidget {
  final Object? codes;
  final String hint;
  final ValueChanged<String> onPick;

  const _StudyLangCell({
    super.key,
    required this.codes,
    required this.hint,
    required this.onPick,
  });

  static const _langs = ['ko', 'en', 'es', 'pt'];

  @override
  Widget build(BuildContext context) {
    final list = [
      for (final c in (codes is List ? codes as List : const [])) '$c',
    ];
    final one = list.length == 1 && _langs.contains(list.first)
        ? list.first
        : null;
    final now = studyLanguagesLabel(list);
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: one,
        isDense: true,
        isExpanded: true,
        hint: Text(
          now.isEmpty ? hint : now,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 15, color: Colors.grey[600]),
        ),
        items: [
          for (final c in _langs)
            DropdownMenuItem(
              value: c,
              child: Text(
                studyLanguageLabel(c),
                style: const TextStyle(fontSize: 15),
              ),
            ),
        ],
        onChanged: (c) {
          if (c != null && c != one) onPick(c);
        },
      ),
    );
  }
}

class _InlineCareCell extends StatefulWidget {
  final String value;
  final String hint;
  final Future<bool> Function(String) onSave;
  const _InlineCareCell({
    super.key,
    required this.value,
    required this.hint,
    required this.onSave,
  });

  @override
  State<_InlineCareCell> createState() => _InlineCareCellState();
}

class _InlineCareCellState extends State<_InlineCareCell> {
  bool _editing = false;
  bool _saving = false;
  final _ctl = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && _editing) _commit();
    });
  }

  @override
  void dispose() {
    _ctl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    _ctl.text = widget.value;
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  Future<void> _commit() async {
    if (!_editing || _saving) return;
    final v = _ctl.text.trim();
    if (v == widget.value.trim()) {
      setState(() => _editing = false);
      return;
    }
    setState(() => _saving = true);
    final ok = await widget.onSave(v);
    if (!mounted) return;
    setState(() {
      _saving = false;
      // 실패하면 적던 글을 남겨 다시 저장할 수 있게 한다.
      _editing = !ok;
    });
  }

  void _cancel() => setState(() => _editing = false);

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      return CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _cancel},
        child: TextField(
          controller: _ctl,
          focusNode: _focus,
          maxLength: 200,
          enabled: !_saving,
          style: const TextStyle(fontSize: 15),
          decoration: const InputDecoration(
            isDense: true,
            counterText: '',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
          onSubmitted: (_) => _commit(),
        ),
      );
    }
    final empty = widget.value.trim().isEmpty;
    return InkWell(
      onTap: _start,
      child: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                empty ? widget.hint : widget.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: empty
                    ? TextStyle(fontSize: 13, color: Colors.grey[500])
                    : const TextStyle(fontSize: 15),
              ),
            ),
            Icon(Icons.edit, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
