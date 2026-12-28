import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:csv/csv.dart';
import '../../l10n/app_localizations.dart';
import '../constants/world_countries.dart';
import 'file_download.dart';
import 'hotel_nights.dart';
import 'money.dart';
import 'roster_sort.dart';
import 'study_language.dart';

// 참가자 데이터 내보내기 서비스
// 헤더·값은 관리자(호출자)의 현재 언어로 출력된다.
class ExportService {
  // 공통 헤더 (현재 언어)
  @visibleForTesting
  static List<String> headersForTest(
    AppLocalizations l10n, {
    required bool withOptions,
  }) => _headers(l10n, withOptions: withOptions);

  @visibleForTesting
  static List<dynamic> rowForTest(
    AppLocalizations l10n,
    Map<String, dynamic> r, {
    required bool withOptions,
  }) => _row(l10n, 0, r, withOptions: withOptions, currency: Currency.usd);

  /// 참가자 명단 칸 — 엑셀 묶음(program_workbook)의 첫 표가 같은 것을 쓴다.
  static List<String> rosterHeaders(AppLocalizations l10n) =>
      _headers(l10n, withOptions: false);

  static List<dynamic> rosterRow(
    AppLocalizations l10n,
    int index,
    Map<String, dynamic> r, {
    required Currency currency,
  }) => _row(l10n, index, r, withOptions: false, currency: currency);

  static List<String> _headers(
    AppLocalizations l10n, {
    required bool withOptions,
  }) => [
    l10n.expColNo,
    l10n.summaryRealName,
    l10n.summaryBibleName,
    l10n.summaryCountry,
    l10n.summaryBranch,
    l10n.regGender,
    l10n.summaryAge,
    // 전화번호(068). 픽업·배차에서 사람을 찾을 때 쓴다. 선택이라 빈 칸이
    // 많지만, 칸 자체가 없으면 적어 둔 번호도 못 쓴다.
    l10n.regPhone,
    // 말씀 공부 언어(034). 분반을 짤 때 맞춰 보는 칸이다(2026-12).
    l10n.colStudyLang,
    // 동반자(069). 이름과 나이를 한 칸에 적는다.
    l10n.expCompanionsCol,
    l10n.expArrFlight,
    l10n.expArrTime,
    l10n.summaryArrAirport,
    // 담당자가 도착 표에 적는 맞이·픽업·수양회 이전 숙소(086·087).
    // 표에서만 보이고 파일에는 하나도 안 나와, 공항에 누가 나가는지와
    // 수양회 전까지 어느 집에 묵는지를 파일로 나눌 수 없었다(2026-12).
    l10n.colGreeter,
    l10n.colPickupBy,
    l10n.colBeforeLodging,
    l10n.expDepFlight,
    l10n.expDepTime,
    l10n.summaryDepAirport,
    // 출발 표의 수양회 이후 숙소·공항까지·특이사항(087·088).
    l10n.colAfterLodging,
    l10n.colDepartureDriver,
    l10n.colDepartureNote,
    l10n.summarySectionFood,
    l10n.mealsSkipsBreakfast,
    if (withOptions) l10n.expOptions,
    l10n.summarySectionRoommate,
    // 수양회 전후 박수(028). 담당자가 호텔 방을 잡을 때 본다.
    l10n.hotelNightsBefore,
    l10n.hotelNightsAfter,
    l10n.expTotalCost,
    // 숙박비는 합계에 섞지 않고 자기 칸을 갖는다 — 호텔에 따로 내는 돈이다.
    l10n.colHotel,
    // 금액 옆에 통화를 따로 둔다. 숫자에 기호를 붙이면 엑셀에서 문자열이 되어
    // 합계를 낼 수 없고, 통화를 아예 빼면 수양회마다 단위가 달라 뜻이 없어진다.
    l10n.cpCurrency,
    l10n.expPaymentStatus,
    l10n.expSubmittedCol,
  ];

  // 항공편 번호 칸. 예매 전이면 그 사실을 적는다 — 빈 칸으로 두면 담당자가
  // "아직 안 적은 사람"과 "아직 안 산 사람"을 구별할 수 없다.
  static String _flightNo(
    AppLocalizations l10n,
    Object? confirmed,
    Map<String, dynamic>? f,
  ) {
    if (confirmed == true) return f?['flight_no'] as String? ?? '';
    if (f?['estimated'] == true) return l10n.expFlightEstimated;
    return f?['flight_no'] as String? ?? '';
  }

  // 박수 칸. 스스로 해결하는 밤(074·075)은 숫자 대신 그렇다고 적는다 —
  // 숫자만 두면 담당자가 그만큼 방을 잡는다. 0 박은 빈 칸.
  static Object _nights(
    AppLocalizations l10n,
    Object? n,
    Object? self,
    bool before,
  ) {
    final nights = (n as num?)?.toInt() ?? 0;
    if (nights <= 0) return '';
    if (self == true) {
      return before
          ? l10n.rosterHotelBeforeSelf(nights)
          : l10n.rosterHotelAfterSelf(nights);
    }
    return nights;
  }

  // 한 참가자의 값 목록 (현재 언어)
  static List<dynamic> _row(
    AppLocalizations l10n,
    int index,
    Map<String, dynamic> r, {
    required bool withOptions,
    required Currency currency,
  }) {
    final arrival = r['arrival_flight'] as Map<String, dynamic>?;
    final departure = r['departure_flight'] as Map<String, dynamic>?;
    final gender = r['gender'] == 'M'
        ? l10n.genderMale
        : (r['gender'] == 'F' ? l10n.genderFemale : '');
    return [
      index + 1,
      r['real_name'] ?? '',
      r['bible_name'] ?? '',
      WorldCountries.display(r['country'] as String?) ?? '',
      r['branch'] ?? '',
      gender,
      r['age'] ?? '',
      r['phone'] ?? '',
      studyLanguagesLabel(r['study_languages']),
      [
        for (final c in (r['companions'] as List? ?? const []))
          (c as Map)['registersSeparately'] == false && c['age'] != null
              ? '${c['name']} (${c['age']})'
              : '${c['name']}',
      ].join(', '),
      _flightNo(l10n, r['arrival_confirmed'], arrival),
      arrival?['scheduled_arrival'] ?? '',
      arrival?['arrival_airport'] ?? '',
      r['arrival_greeter'] ?? '',
      r['arrival_pickup_by'] ?? '',
      r['arrival_lodging'] ?? '',
      _flightNo(l10n, r['departure_confirmed'], departure),
      departure?['scheduled_departure'] ?? '',
      departure?['departure_airport'] ?? '',
      r['after_retreat_lodging'] ?? '',
      r['departure_driver'] ?? '',
      r['departure_note'] ?? '',
      r['food_requirements'] ?? '',
      r['skips_breakfast'] == true ? l10n.xlsYes : '',
      if (withOptions) '', // 옵션명은 별도 조인 필요
      r['roommate_preference'] ?? '',
      _nights(l10n, r['hotel_nights_before'], r['hotel_before_self'], true),
      _nights(l10n, r['hotel_nights_after'], r['hotel_after_self'], false),
      Money.parse(r['total_cost']) ?? 0,
      // 박수가 0 이면 낼 것이 없다는 뜻이므로 빈 칸으로 둔다. 0 을 적으면
      // 표에서 합계를 낼 때 아직 안 센 사람과 구별되지 않는다.
      //
      // 스스로 해결하는 밤(074·075)은 값을 안 매기므로 빼고 센다.
      chargeableHotelNights(
                before: (r['hotel_nights_before'] as num?)?.toInt() ?? 0,
                after: (r['hotel_nights_after'] as num?)?.toInt() ?? 0,
                beforeSelf: r['hotel_before_self'] == true,
                afterSelf: r['hotel_after_self'] == true,
              ) >
              0
          ? (Money.parse(r['hotel_cost']) ?? 0)
          : '',
      currency.code,
      // 명단 API 는 입금을 payment 묶음으로 준다. 예전에는 없는 칸
      // (payment_status)을 읽어 모두 "미등록" 으로 나갔다.
      switch ((r['payment'] as Map?)?['status'] ?? r['payment_status']) {
        'confirmed' => l10n.dashPayConfirmed,
        'pending' => l10n.dashPayPending,
        null => l10n.expUnregistered,
        final other => '$other',
      },
      r['submitted'] == true ? l10n.dashStatusDone : l10n.expIncomplete,
    ];
  }

  // CSV 내보내기
  static Future<void> exportToCsv(
    List<Map<String, dynamic>> registrations,
    String programName,
    AppLocalizations l10n, {
    Currency currency = Currency.usd,
  }) async {
    // 국가 → 지부 → 이름(2026-11). 모든 내보내기가 같은 순서다.
    registrations = sortedForExport(registrations);
    final rows = <List<dynamic>>[_headers(l10n, withOptions: true)];
    for (var i = 0; i < registrations.length; i++) {
      rows.add(
        _row(l10n, i, registrations[i], withOptions: true, currency: currency),
      );
    }

    final csv = const ListToCsvConverter().convert(rows);
    // 앞의 BOM 이 없으면 엑셀이 한국어·스페인어 글자를 깨뜨려 연다.
    // 파일은 saveBytes 로 낸다 — 임시 폴더에 쓰는 방식은 웹에서 안 된다.
    await saveBytes(
      Uint8List.fromList(utf8.encode('\uFEFF$csv')),
      '${programName}_${l10n.expRoster}.csv',
      subject: '$programName ${l10n.expRoster}',
    );
  }
}
