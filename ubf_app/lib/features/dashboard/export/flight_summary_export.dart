import 'package:intl/intl.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/arrival_tally.dart';
import '../../../core/utils/roster_sort.dart';
import 'program_workbook.dart';

// 도착·출발 보기에서 내보낼 때 명단 앞에 붙이는 셈(2026-11).
//
// 화면 왼쪽의 공항별·날짜별 셈을 그대로 파일에 넣고, 하나를 더한다 —
// **날짜·시각·공항별**. 마중 차는 "20일 09:30 EZE 에 몇 명" 단위로 잡는다.
// 화면 왼쪽은 좁아서 거기까지 못 보여 주지만, 파일은 그것을 위해 받는다.
//
// 셈은 지금 표에 남은 사람들 것이다(화면과 같다). 같은 편으로 오는 동반자
// 까지 센다.

/// 셈 시트들 — 공항별, 날짜별, 날짜·시각별. 명단은 부르는 쪽이 붙인다.
List<ExportSheet> flightSummarySheets(
  AppLocalizations l10n,
  String locale,
  Iterable<Map<String, dynamic>> rows,
  FlightLeg leg,
) {
  final list = sortedForExport(rows);
  final tally = ArrivalTally.of(list, leg: leg);
  String airport(String k) => k.isEmpty ? l10n.arrSumNoAirport : k;
  String day(String k) {
    final d = DateTime.tryParse(k);
    return d == null
        ? l10n.arrSumNoDay
        : DateFormat('yyyy-MM-dd (E)', locale).format(d);
  }

  final byAirport = ExportSheet(
    l10n.arrSumByAirport,
    [
      l10n.xlsColAirport,
      l10n.xlsColHeads,
      l10n.arrSumConfirmed,
      l10n.arrSumEstimated,
    ],
    [
      for (final e in tally.byAirport)
        [
          airport(e.key),
          e.value.heads,
          e.value.heads - e.value.estimated,
          e.value.estimated,
        ],
      [
        l10n.flxTotal,
        tally.heads,
        tally.heads - tally.estimated,
        tally.estimated,
      ],
    ],
    highlightRows: {
      for (var i = 0; i < tally.byAirport.length; i++)
        if (tally.byAirport[i].key == 'AEP') i,
    },
  );

  final byDay = ExportSheet(
    l10n.arrSumByDay,
    [
      l10n.flxColDate,
      l10n.xlsColHeads,
      l10n.arrSumConfirmed,
      l10n.arrSumEstimated,
      l10n.flxColAirports,
    ],
    [
      for (final d in tally.byDay)
        [
          day(d.day),
          d.count.heads,
          d.count.heads - d.count.estimated,
          d.count.estimated,
          d.airports.map((a) => '${airport(a.key)} ${a.value}').join(' · '),
        ],
      [
        l10n.flxTotal,
        tally.heads,
        tally.heads - tally.estimated,
        tally.estimated,
        '',
      ],
    ],
  );

  // 날짜·시각·공항이 같은 사람들을 한 줄로.
  final slots =
      <
        String,
        ({
          String day,
          String time,
          String airport,
          Set<String> flights,
          Set<String> greeters,
          List<String> people,
          int heads,
          int estimated,
        })
      >{};
  for (final r in list) {
    final d = legDayKey(r, leg);
    final t = legTimeKey(r, leg);
    final a = legAirportKey(r, leg);
    final key = '$d|$t|$a';
    final n = arrivalHeads(r);
    final est = r[leg.confirmedKey] != true;
    final f = '${(r[leg.flightKey] as Map?)?['flight_no'] ?? ''}'.trim();
    final cur =
        slots[key] ??
        (
          day: d,
          time: t,
          airport: a,
          flights: <String>{},
          greeters: <String>{},
          people: <String>[],
          heads: 0,
          estimated: 0,
        );
    if (f.isNotEmpty && !est) cur.flights.add(f);
    // 누가 공항에서 맞이하는지(2026-12). 도착 표에서 담당자가 적은 값을
    // 그 시각 묶음에 모은다. 같은 분이 여럿을 맞으면 한 번만.
    final g = '${r['arrival_greeter'] ?? ''}'.trim();
    if (leg == FlightLeg.arrival && g.isNotEmpty) cur.greeters.add(g);
    cur.people.add(n > 1 ? '${_shownName(r)} +${n - 1}' : _shownName(r));
    slots[key] = (
      day: cur.day,
      time: cur.time,
      airport: cur.airport,
      flights: cur.flights,
      greeters: cur.greeters,
      people: cur.people,
      heads: cur.heads + n,
      estimated: cur.estimated + (est ? n : 0),
    );
  }
  // 이른 날, 이른 시각부터. 모르는 날·시각은 그 묶음의 맨 뒤.
  int blankLast(String a, String b) =>
      a.isEmpty != b.isEmpty ? (a.isEmpty ? 1 : -1) : a.compareTo(b);
  final ordered = slots.values.toList()
    ..sort((x, y) {
      final c = blankLast(x.day, y.day);
      if (c != 0) return c;
      final t = blankLast(x.time, y.time);
      return t != 0 ? t : blankLast(x.airport, y.airport);
    });
  final bySlot = ExportSheet(
    l10n.flxSheetBySlot,
    [
      l10n.flxColDate,
      l10n.xlsColTime,
      l10n.xlsColAirport,
      l10n.xlsColFlight,
      l10n.xlsColHeads,
      l10n.arrSumEstimated,
      if (leg == FlightLeg.arrival) l10n.colGreeter,
      l10n.flxColPeople,
    ],
    [
      for (final s in ordered)
        [
          day(s.day),
          s.time.isEmpty ? l10n.flxNoTime : s.time,
          airport(s.airport),
          (s.flights.toList()..sort()).join(', '),
          s.heads,
          s.estimated == 0 ? null : s.estimated,
          if (leg == FlightLeg.arrival) s.greeters.join(', '),
          s.people.join(', '),
        ],
    ],
    highlightRows: {
      for (var i = 0; i < ordered.length; i++)
        if (ordered[i].airport == 'AEP') i,
    },
  );

  return [byAirport, byDay, bySlot];
}

/// 화면에 보이는 이름 — 세례명이 있으면 그것.
String _shownName(Map<String, dynamic> r) {
  final bible = '${r['bible_name'] ?? ''}'.trim();
  final real = '${r['real_name'] ?? ''}'.trim();
  final account = '${r['account_name'] ?? ''}'.trim();
  return bible.isNotEmpty
      ? bible
      : real.isNotEmpty
      ? real
      : account;
}
