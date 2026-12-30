import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/constants/admin_scopes.dart';
import '../../../core/constants/world_countries.dart';
import '../../../core/utils/api_client.dart';
import '../../../core/utils/arrival_tally.dart';
import '../../../core/utils/export_service.dart';
import '../../../core/utils/file_download.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/roster_sort.dart';
import '../../../core/utils/service_role_label.dart';
import '../../registration/widgets/cancel_sheet.dart';

// 대시보드의 모든 표를 엑셀 한 파일로(2026-11).
//
// 카드마다 표가 따로 있고 각 표에서 내려받을 수 있었지만, 담당자는 회의에
// 들고 갈 파일 하나를 원했다. 표마다 시트 하나를 만들고, 맨 앞에 카드의
// 숫자를 모은 요약 시트를 둔다. 같은 시트를 하나씩 내려받을 수도 있다 —
// 만드는 길은 하나라서 둘의 내용이 어긋나지 않는다.
//
// 공동 관리자는 맡은 분야의 시트만 받는다. 안 맡은 분야의 자료는 서버가
// 403 으로 막으므로, 아예 묻지 않는다.

enum WorkbookSheet {
  summary,
  roster,
  companions,
  payments,
  tours,
  meals,
  arrival,
  departure,
  volunteers,
  serviceRoles,
  cancelled,
}

/// 이 사람이 받을 수 있는 시트들. [mine] 이 null 이면 모든 분야를 맡았다.
List<WorkbookSheet> sheetsFor(Set<String>? mine) {
  bool sees(String s) => canSee(mine, s);
  return [
    WorkbookSheet.summary,
    if (sees('registration')) ...[
      WorkbookSheet.roster,
      WorkbookSheet.companions,
      WorkbookSheet.payments,
      WorkbookSheet.tours,
      WorkbookSheet.meals,
      WorkbookSheet.arrival,
      WorkbookSheet.departure,
    ],
    if (sees('service')) ...[
      WorkbookSheet.volunteers,
      WorkbookSheet.serviceRoles,
    ],
    if (sees('registration') || sees('ledger')) WorkbookSheet.cancelled,
  ];
}

String sheetTitle(AppLocalizations l10n, WorkbookSheet s) => switch (s) {
  WorkbookSheet.summary => l10n.xlsSheetSummary,
  WorkbookSheet.roster => l10n.expRoster,
  WorkbookSheet.companions => l10n.xlsSheetCompanions,
  WorkbookSheet.payments => l10n.tblPayments,
  WorkbookSheet.tours => l10n.dashStatTours,
  WorkbookSheet.meals => l10n.dashStatFoodRestriction,
  WorkbookSheet.arrival => l10n.dashStatArrival,
  WorkbookSheet.departure => l10n.xlsSheetDeparture,
  WorkbookSheet.volunteers => l10n.dashStatVolunteers,
  WorkbookSheet.serviceRoles => l10n.xlsSheetServiceRoles,
  WorkbookSheet.cancelled => l10n.cancelledListTitle,
};

/// 시트를 만드는 데 쓰는 자료. 필요한 것만 채운다.
class WorkbookData {
  final Map<String, dynamic> program;
  final Map<String, dynamic>? stats;
  final List<Map<String, dynamic>>? registrations;
  final Map<String, dynamic>? tours;
  final Map<String, dynamic>? meals;
  final Map<String, dynamic>? board;
  final List<Map<String, dynamic>>? cancelled;

  const WorkbookData({
    required this.program,
    this.stats,
    this.registrations,
    this.tours,
    this.meals,
    this.board,
    this.cancelled,
  });

  Currency get currency => Currency.of(program['currency'] as String?);

  /// 주최국. 국내 수양회거나 모르면 null.
  String? get hostCountry => hostCountryOf(program);
}

class ExportSheet {
  final String title;
  final List<String> headers;
  final List<List<Object?>> rows;

  /// 노란 바탕으로 칠할 줄([rows] 의 번호). 도착·출발에서 AEP(아에로파르케)
  /// 로 오가는 사람을 EZE 와 한눈에 갈라 보려고 쓴다(2026-12) — 두 공항은
  /// 차로 한 시간 떨어져 있어, 섞여 읽히면 마중 차가 엉뚱한 데로 간다.
  final Set<int> highlightRows;

  const ExportSheet(
    this.title,
    this.headers,
    this.rows, {
    this.highlightRows = const {},
  });
}

List<Map<String, dynamic>> _maps(Object? v) => [
  for (final x in (v as List?) ?? const [])
    if (x is Map) Map<String, dynamic>.from(x),
];

/// 서버에서 [sheets] 에 필요한 것만 받아 온다.
Future<WorkbookData> loadWorkbookData(
  String programId,
  List<WorkbookSheet> sheets, {
  required Map<String, dynamic> program,
  Map<String, dynamic>? stats,
}) async {
  bool needs(Iterable<WorkbookSheet> any) => any.any(sheets.contains);
  final summary = sheets.contains(WorkbookSheet.summary);
  final regsNeeded =
      summary ||
      needs([
        WorkbookSheet.roster,
        WorkbookSheet.companions,
        WorkbookSheet.payments,
        WorkbookSheet.arrival,
        WorkbookSheet.departure,
      ]);
  // 요약은 받을 수 있는 것만으로 만든다 — 안 맡은 분야를 물으면 403 이다.
  final mine = scopesOf(stats?['myScopes']);
  bool sees(String s) => canSee(mine, s);

  Future<T?> maybe<T>(bool want, Future<T> Function() f) async =>
      want ? await f() : null;

  final results = await Future.wait([
    maybe(
      regsNeeded && sees('registration'),
      () => ApiClient.getProgramRegistrations(programId),
    ),
    maybe(
      (summary || needs([WorkbookSheet.tours])) && sees('registration'),
      () => ApiClient.getTourSignups(programId),
    ),
    maybe(
      (summary || needs([WorkbookSheet.meals])) && sees('registration'),
      () => ApiClient.getProgramMeals(programId),
    ),
    maybe(
      (summary ||
              needs([WorkbookSheet.volunteers, WorkbookSheet.serviceRoles])) &&
          sees('service'),
      () => ApiClient.getServiceBoard(programId),
    ),
    maybe(
      (summary || needs([WorkbookSheet.cancelled])) &&
          (sees('registration') || sees('ledger')),
      () => ApiClient.getCancelledRegistrations(programId),
    ),
  ]);
  return WorkbookData(
    program: program,
    stats: stats,
    registrations: results[0] == null ? null : _maps(results[0]),
    tours: results[1] as Map<String, dynamic>?,
    meals: results[2] as Map<String, dynamic>?,
    board: results[3] as Map<String, dynamic>?,
    cancelled: results[4] == null ? null : _maps(results[4]),
  );
}

// ── 칸 값 ────────────────────────────────────────────────

String _name(Map<String, dynamic> r) {
  final bible = '${r['bible_name'] ?? ''}'.trim();
  final real = '${r['real_name'] ?? r['name'] ?? ''}'.trim();
  if (bible.isEmpty || bible == real) return real;
  if (real.isEmpty) return bible;
  return '$bible ($real)';
}

String _country(Object? c) => WorldCountries.display(c as String?) ?? '';

String _gender(AppLocalizations l10n, Object? g) => switch (g) {
  'M' => l10n.genderMale,
  'F' => l10n.genderFemale,
  _ => '',
};

/// "2027-01-20T09:30" → "2027-01-20 09:30". 엑셀이 날짜로 읽기 쉽다.
String _when(Object? iso) {
  final s = '${iso ?? ''}';
  if (s.length < 10) return s;
  return s.length >= 16 ? s.substring(0, 16).replaceAll('T', ' ') : s;
}

String _day(Object? iso) {
  final s = '${iso ?? ''}';
  return s.length >= 10 ? s.substring(0, 10) : s;
}

/// 함께 오는 동반자 — 따로 등록했거나 자기 계정으로도 등록한 사람은 자기
/// 줄이 있으므로 뺀다(companion_cover.js).
Iterable<Map> _joining(Map<String, dynamic> r) =>
    ((r['companions'] as List?) ?? const []).whereType<Map>().where(
      (c) =>
          c['registersSeparately'] != true && c['hasOwnRegistration'] != true,
    );

// ── 시트 ────────────────────────────────────────────────

List<ExportSheet> buildSheets(
  AppLocalizations l10n,
  WorkbookData d,
  List<WorkbookSheet> which,
) => [for (final s in which) ?_build(l10n, d, s)];

ExportSheet? _build(AppLocalizations l10n, WorkbookData d, WorkbookSheet s) {
  final title = sheetTitle(l10n, s);
  // 모든 시트의 줄은 국가 → 지부 → 이름(2026-11). 투어·봉사 역할은 그
  // 묶음 안에서 같은 순서로 선다.
  final regs = d.registrations == null
      ? null
      : sortedForExport(d.registrations!);
  switch (s) {
    case WorkbookSheet.summary:
      return ExportSheet(title, [
        l10n.xlsColItem,
        l10n.xlsColValue,
      ], _summary(l10n, d));
    case WorkbookSheet.roster:
      if (regs == null) return null;
      return ExportSheet(title, ExportService.rosterHeaders(l10n), [
        for (var i = 0; i < regs.length; i++)
          ExportService.rosterRow(l10n, i, regs[i], currency: d.currency),
      ]);
    case WorkbookSheet.companions:
      if (regs == null) return null;
      return ExportSheet(
        title,
        [
          l10n.xlsColPrimary,
          l10n.summaryCountry,
          l10n.summaryRealName,
          l10n.summaryAge,
          l10n.regGender,
          l10n.xlsColSeparate,
          l10n.xlsColSameFlight,
        ],
        [
          for (final r in regs)
            for (final c
                in ((r['companions'] as List?) ?? const []).whereType<Map>())
              [
                _name(r),
                _country(r['country']),
                c['name'] ?? '',
                c['age'],
                _gender(l10n, c['gender']),
                c['registersSeparately'] == true ? l10n.xlsYes : '',
                c['sameFlightAsPrimary'] == false ? '' : l10n.xlsYes,
              ],
        ],
      );
    case WorkbookSheet.payments:
      if (regs == null) return null;
      return ExportSheet(
        title,
        [
          l10n.summaryRealName,
          l10n.summaryCountry,
          l10n.summaryBranch,
          l10n.expTotalCost,
          l10n.xlsColPaid,
          l10n.cpCurrency,
          l10n.expPaymentStatus,
        ],
        [
          for (final r in regs)
            () {
              final pay = (r['payment'] as Map?) ?? const {};
              return [
                _name(r),
                _country(r['country']),
                r['branch'] ?? '',
                Money.parse(r['amount_due']),
                Money.parse(pay['amount']),
                d.currency.code,
                switch (pay['status']) {
                  'confirmed' => l10n.dashPayConfirmed,
                  'pending' => l10n.dashPayPending,
                  _ => l10n.dashPayNone,
                },
              ];
            }(),
        ],
      );
    case WorkbookSheet.tours:
      final tours = d.tours;
      if (tours == null) return null;
      return ExportSheet(
        title,
        [
          l10n.xlsColTour,
          l10n.summaryRealName,
          l10n.xlsColKind,
          l10n.summaryCountry,
          l10n.summaryBranch,
          l10n.regGender,
          l10n.summaryAge,
          l10n.expSubmittedCol,
        ],
        [
          for (final t in _maps(tours['tours']))
            for (final p in sortedForExport(_maps(t['people'])))
              [
                t['name'] ?? '',
                _name(p),
                p['is_companion'] == true
                    ? l10n.xlsKindCompanion
                    : l10n.xlsKindSelf,
                _country(p['country']),
                p['branch'] ?? '',
                _gender(l10n, p['gender']),
                p['age'],
                p['submitted'] == true
                    ? l10n.dashStatusDone
                    : l10n.expIncomplete,
              ],
        ],
      );
    case WorkbookSheet.meals:
      final meals = d.meals;
      if (meals == null) return null;
      return ExportSheet(
        title,
        [
          l10n.summaryRealName,
          l10n.summaryCountry,
          l10n.summaryBranch,
          l10n.summarySectionFood,
          l10n.mealsSkipsBreakfast,
        ],
        [
          for (final p in sortedForExport(_maps(meals['people'])))
            [
              _name(p),
              _country(p['country']),
              p['branch'] ?? '',
              p['food_requirements'] ?? '',
              p['skips_breakfast'] == true ? l10n.xlsYes : '',
            ],
        ],
      );
    case WorkbookSheet.arrival:
    case WorkbookSheet.departure:
      if (regs == null) return null;
      final arrival = s == WorkbookSheet.arrival;
      final key = arrival ? 'arrival_flight' : 'departure_flight';
      final rows = regs
          .where(
            (r) => arrival
                ? arrivalRow(r, d.hostCountry)
                : r[key] != null && (!isHostCountry(r, d.hostCountry)),
          )
          .toList();
      final airportField = arrival ? 'arrival_airport' : 'departure_airport';
      return ExportSheet(
        title,
        [
          l10n.summaryRealName,
          l10n.summaryCountry,
          l10n.xlsColHeads,
          l10n.xlsColFlight,
          l10n.xlsColAirport,
          l10n.xlsColAirportAsTyped,
          l10n.xlsColTime,
          l10n.xlsColTicket,
          l10n.regPhone,
          // 담당자가 도착·출발 표에 적는 칸(086~088). 표에만 보이고 이
          // 시트에는 없었다 — 공항에 누가 나가는지, 수양회 전까지 어느 집에
          // 묵는지가 파일에 하나도 안 나왔다(2026-12). 뒤에 붙여 앞 칸의
          // 자리는 그대로 둔다.
          if (arrival) ...[
            l10n.colGreeter,
            l10n.colPickupBy,
            l10n.colBeforeLodging,
          ] else ...[
            l10n.colAfterLodging,
            l10n.colDepartureDriver,
            l10n.colDepartureNote,
          ],
        ],
        [
          for (final r in rows)
            () {
              final f = (r[key] as Map?) ?? const {};
              final confirmed = arrival
                  ? r['arrival_confirmed'] == true
                  : r['departure_confirmed'] == true;
              final airport = arrival
                  ? f['arrival_airport']
                  : f['departure_airport'];
              return [
                _name(r),
                _country(r['country']),
                // 같은 편으로 오는 사람 수 — 마중 차 자리를 잡는 숫자.
                arrival
                    ? arrivalHeads(r)
                    : 1 +
                          _joining(r)
                              .where((c) => c['sameFlightAsPrimary'] != false)
                              .length,
                f['flight_no'] ?? '',
                airportKey(airport),
                airport ?? '',
                _when(
                  arrival ? f['scheduled_arrival'] : f['scheduled_departure'],
                ),
                confirmed ? l10n.arrSumConfirmed : l10n.arrSumEstimated,
                r['phone'] ?? '',
                for (final col
                    in arrival
                        ? const [
                            'arrival_greeter',
                            'arrival_pickup_by',
                            'arrival_lodging',
                          ]
                        : const [
                            'after_retreat_lodging',
                            'departure_driver',
                            'departure_note',
                          ])
                  r[col] ?? '',
              ];
            }(),
        ],
        highlightRows: {
          for (var i = 0; i < rows.length; i++)
            if (isAeroparque((rows[i][key] as Map?)?[airportField])) i,
        },
      );
    case WorkbookSheet.volunteers:
      final board = d.board;
      if (board == null) return null;
      return ExportSheet(
        title,
        [
          l10n.summaryRealName,
          l10n.summaryCountry,
          l10n.summaryBranch,
          l10n.xlsColResources,
          l10n.xlsColNote,
        ],
        [
          for (final v in sortedForExport(_maps(board['volunteers'])))
            [
              v['real_name'] ?? '',
              _country(v['country']),
              v['branch'] ?? '',
              [
                for (final k in (v['resources'] as List?) ?? const [])
                  volunteerResourceLabel(l10n, '$k'),
              ].join(', '),
              v['note'] ?? '',
            ],
        ],
      );
    case WorkbookSheet.serviceRoles:
      final board = d.board;
      if (board == null) return null;
      return ExportSheet(
        title,
        [
          l10n.xlsColRole,
          l10n.summaryRealName,
          l10n.summaryCountry,
          l10n.xlsColStatus,
          l10n.xlsColLead,
          l10n.xlsColNote,
        ],
        [
          for (final role in _maps(board['roles']))
            for (final p in sortedForExport(_maps(role['people'])))
              [
                serviceRoleLabel(l10n, role),
                _name(p),
                _country(p['country']),
                serviceStatusLabel(l10n, p['status'] as String?),
                p['is_lead'] == true ? l10n.xlsYes : '',
                p['note'] ?? '',
              ],
        ],
      );
    case WorkbookSheet.cancelled:
      final list = d.cancelled;
      if (list == null) return null;
      return ExportSheet(
        title,
        [
          l10n.summaryRealName,
          l10n.xlsColHeads,
          l10n.xlsColCancelledAt,
          l10n.xlsColCancelledBy,
          l10n.xlsColReason,
          l10n.xlsColPaid,
          l10n.xlsColRefunded,
          l10n.cpCurrency,
        ],
        [
          for (final c in sortedForExport(list))
            [
              _name(c),
              c['heads'],
              _day(c['cancelled_at']),
              c['cancelled_by_self'] == true
                  ? l10n.cxlRoleSelf
                  : (c['cancelled_by_name'] ?? ''),
              cancelReasonLine(l10n, c),
              (c['payment'] as Map?)?['status'] == 'confirmed'
                  ? Money.parse((c['payment'] as Map)['amount'])
                  : null,
              c['refunded_at'] == null
                  ? null
                  : Money.parse(c['refunded_amount']),
              d.currency.code,
            ],
        ],
      );
  }
}

/// 요약 — 카드의 숫자들을 줄로.
List<List<Object?>> _summary(AppLocalizations l10n, WorkbookData d) {
  final out = <List<Object?>>[];
  final regs = d.registrations;
  if (regs != null) {
    final companions = regs.fold<int>(0, (n, r) => n + _joining(r).length);
    out
      ..add([l10n.xlsSumPeople, regs.length + companions])
      ..add([l10n.xlsSumRegs, regs.length])
      ..add([l10n.xlsSumCompanions, companions]);
    final host = d.hostCountry;
    if (host != null) {
      final foreign = regs.where(
        (r) => r['country'] != null && r['country'] != host,
      );
      out.add([
        l10n.xlsSumForeign,
        foreign.fold<int>(0, (n, r) => n + 1 + _joining(r).length),
      ]);
    }
  }
  final tours = d.tours;
  if (tours != null) {
    for (final t in _maps(tours['tours'])) {
      final cap = t['capacity'];
      out.add([
        l10n.xlsSumTour('${t['name'] ?? ''}'),
        cap == null ? t['signup_count'] : '${t['signup_count']} / $cap',
      ]);
    }
  }
  final meals = d.meals;
  if (meals != null) {
    out.add([l10n.dashStatFoodRestriction, _maps(meals['people']).length]);
  }
  final board = d.board;
  if (board != null) {
    out.add([l10n.dashStatVolunteers, _maps(board['volunteers']).length]);
  }
  if (regs != null) {
    final t = ArrivalTally.of(regs.where((r) => arrivalRow(r, d.hostCountry)));
    out.add([l10n.arrSumTitle, t.heads]);
    for (final a in t.byAirport) {
      out.add([
        l10n.xlsSumArrAirport(a.key.isEmpty ? l10n.arrSumNoAirport : a.key),
        a.value.heads,
      ]);
    }
    for (final day in t.byDay) {
      out.add([
        l10n.xlsSumArrDay(day.day.isEmpty ? l10n.arrSumNoDay : day.day),
        day.count.heads,
      ]);
    }
  }
  final cancelled = d.cancelled;
  if (cancelled != null) {
    out.add([l10n.cancelledListTitle, cancelled.length]);
  }
  return out;
}

// ── 파일 ────────────────────────────────────────────────

/// 시트 이름 — 엑셀은 31자까지, []:*?/\ 를 못 쓴다. 넘기면 파일이 안 열린다.
String _sheetName(String s, Set<String> used) {
  var n = s.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
  if (n.isEmpty) n = 'Sheet';
  if (n.length > 31) n = n.substring(0, 31);
  var unique = n;
  for (var i = 2; used.contains(unique); i++) {
    final tail = ' $i';
    unique = '${n.substring(0, (31 - tail.length).clamp(0, n.length))}$tail';
  }
  used.add(unique);
  return unique;
}

Uint8List? encodeWorkbook(List<ExportSheet> sheets) {
  if (sheets.isEmpty) return null;
  final excel = Excel.createExcel();
  final defaultSheet = excel.getDefaultSheet();
  final headerStyle = CellStyle(
    bold: true,
    backgroundColorHex: ExcelColor.fromHexString('#455A64'),
    fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
  );
  // 인쇄해도 글자가 묻히지 않는 옅은 노랑.
  final highlightStyle = CellStyle(
    backgroundColorHex: ExcelColor.fromHexString('#FFF176'),
  );
  final used = <String>{};
  for (var si = 0; si < sheets.length; si++) {
    final s = sheets[si];
    final name = _sheetName(s.title, used);
    // 새 파일에 딸려 오는 빈 "Sheet1" 을 첫 시트로 쓴다. 남겨 두면 빈
    // 시트가 맨 앞에 열린다.
    if (si == 0 && defaultSheet != null) excel.rename(defaultSheet, name);
    final sheet = excel[name];
    for (var c = 0; c < s.headers.length; c++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0),
      );
      cell.value = TextCellValue(s.headers[c]);
      cell.cellStyle = headerStyle;
    }
    for (var r = 0; r < s.rows.length; r++) {
      for (var c = 0; c < s.rows[r].length; c++) {
        final v = s.rows[r][c];
        if (v == null || (v is String && v.isEmpty)) continue;
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1))
            .value = switch (v) {
          int() => IntCellValue(v),
          num() => DoubleCellValue(v.toDouble()),
          // 숫자로 적힌 글자도 숫자로 — 엑셀에서 합계를 낼 수 있게.
          // 전화번호는 앞의 0·+ 가 날아가므로 그대로 둔다.
          String()
              when RegExp(r'^-?\d+(\.\d+)?$').hasMatch(v) &&
                  !v.startsWith('0') =>
            num.parse(v) is int
                ? IntCellValue(num.parse(v) as int)
                : DoubleCellValue(num.parse(v).toDouble()),
          _ => TextCellValue('$v'),
        };
      }
      // 칠할 줄은 빈 칸까지 칠한다 — 값이 있는 칸만 칠하면 줄이 끊겨
      // 보여 어디까지가 한 사람인지 흐려진다. 값을 넣으면 그 칸의 모양이
      // 지워지므로 값을 다 넣은 뒤에 칠한다.
      if (s.highlightRows.contains(r)) {
        final width = s.rows[r].length > s.headers.length
            ? s.rows[r].length
            : s.headers.length;
        for (var c = 0; c < width; c++) {
          sheet
                  .cell(
                    CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1),
                  )
                  .cellStyle =
              highlightStyle;
        }
      }
    }
    for (var c = 0; c < s.headers.length; c++) {
      sheet.setColumnWidth(c, si == 0 && c == 0 ? 34 : 18);
    }
  }
  // 파일을 열면 첫 시트(요약)가 보이게.
  excel.setDefaultSheet(used.first);
  final bytes = excel.encode();
  return bytes == null ? null : Uint8List.fromList(bytes);
}

/// 내려받는다. [which] 가 여럿이면 한 파일에 시트 여럿.
Future<void> exportProgramWorkbook({
  required AppLocalizations l10n,
  required String programId,
  required Map<String, dynamic> program,
  required Map<String, dynamic>? stats,
  required List<WorkbookSheet> which,
}) async {
  final data = await loadWorkbookData(
    programId,
    which,
    program: program,
    stats: stats,
  );
  final sheets = buildSheets(l10n, data, which);
  final bytes = encodeWorkbook(sheets);
  if (bytes == null) return;
  final programName = '${program['name'] ?? 'program'}';
  final what = which.length == 1
      ? sheetTitle(l10n, which.single)
      : l10n.xlsSheetSummary;
  final base = which.length == 1 ? '${programName}_$what' : programName;
  await saveBytes(
    bytes,
    '${base.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}.xlsx',
    subject: '$programName · $what',
  );
}
