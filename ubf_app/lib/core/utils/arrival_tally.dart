// 도착·출발 비행 표 왼쪽의 셈 — 공항별, 날짜별 인원.
//
// 마중·배웅 차를 몇 대, 어느 공항으로, 며칠에 보낼지 정하는 데 쓴다.
// 그래서 줄(등록) 수가 아니라 **사람 수**를 센다 — 같은 편으로 오는
// 동반자까지 넣는다. 따로 등록한 동반자는 자기 줄이 있으므로 넣지 않는다
// (두 번 세면 차가 남는다).

import 'roster_sort.dart';

/// 공항 칸은 사람이 손으로 적는다 — "ezeiza", "EZE", "Buenos Aires ( AEP)".
/// 같은 공항이 셋으로 갈리면 셈이 쓸모없으므로 IATA 세 글자로 모은다.
/// 모르는 것은 적은 그대로(앞뒤 공백만 뺀다). 비었으면 ''.
String airportKey(Object? raw) {
  final s = '${raw ?? ''}'.trim();
  if (s.isEmpty) return '';
  final lower = s.toLowerCase();
  // 부에노스아이레스의 두 공항은 이름으로 적는 사람이 많다.
  if (lower.contains('ezeiza') || lower.contains('pistarini')) return 'EZE';
  if (lower.contains('aeroparque') || lower.contains('newbery')) return 'AEP';
  // 괄호 안이나 단어 하나로 적힌 세 글자 대문자 코드.
  final paren = RegExp(r'\(\s*([A-Za-z]{3})\s*\)').firstMatch(s);
  if (paren != null) return paren.group(1)!.toUpperCase();
  if (RegExp(r'^[A-Za-z]{3}$').hasMatch(s)) return s.toUpperCase();
  final code = RegExp(r'\b([A-Z]{3})\b').firstMatch(s);
  if (code != null) return code.group(1)!;
  return s;
}

/// 아에로파르케(AEP)인가. 엑셀에서 EZE 와 갈라 칠할 때 쓴다(2026-12).
bool isAeroparque(Object? raw) => airportKey(raw) == 'AEP';

/// 주최국. 국제 수양회가 아니거나 모르면 null — 그때는 아무도 빼지 않는다.
String? hostCountryOf(Map<String, dynamic>? program) =>
    program?['program_type'] == 'international'
    ? program!['host_country'] as String?
    : null;

/// 주최국에서 오는 사람인가.
bool isHostCountry(Map<String, dynamic> r, String? hostCountry) =>
    hostCountry != null && r['country'] == hostCountry;

/// 비행의 어느 쪽인가. 도착(마중)과 출발(배웅)은 같은 셈을 쓴다.
enum FlightLeg {
  arrival(
    'arrival_flight',
    'arrival_airport',
    'scheduled_arrival',
    'arrival_confirmed',
  ),
  departure(
    'departure_flight',
    'departure_airport',
    'scheduled_departure',
    'departure_confirmed',
  );

  const FlightLeg(
    this.flightKey,
    this.airportField,
    this.timeField,
    this.confirmedKey,
  );
  final String flightKey;
  final String airportField;
  final String timeField;
  final String confirmedKey;
}

/// 그 쪽 비행 표에 넣을 줄인가 — 비행을 적었고, 주최국 사람이 아니다.
bool legRow(Map<String, dynamic> r, String? hostCountry, FlightLeg leg) =>
    r[leg.flightKey] != null && !isHostCountry(r, hostCountry);

/// 그 쪽 비행의 날(yyyy-MM-dd). 모르면 ''.
String legDayKey(Map<String, dynamic> r, FlightLeg leg) {
  final f = r[leg.flightKey] as Map?;
  final when = '${f?[leg.timeField] ?? ''}';
  return when.length >= 10 ? when.substring(0, 10) : '';
}

/// 그 쪽 비행의 시각(HH:mm). 모르면 ''.
///
/// 날짜만 적으면 시각이 00:00 으로 저장된다. 자정에 내리는 편은 드물고,
/// 00:00 을 그대로 두면 날짜만 적은 사람이 모두 "자정 도착" 한 무리로
/// 묶여 그 시각에 차를 보내게 된다. 그래서 00:00 은 모르는 시각으로 본다.
String legTimeKey(Map<String, dynamic> r, FlightLeg leg) {
  final f = r[leg.flightKey] as Map?;
  final when = '${f?[leg.timeField] ?? ''}';
  if (when.length < 16) return '';
  final t = when.substring(11, 16);
  return t == '00:00' ? '' : t;
}

/// 도착·출발 표를 내보낼 줄 순서(2026-12): **날짜 → 시각**, 같으면 국가 →
/// 지부 → 이름. 맞이·배웅 담당자는 파일을 위에서부터 시간 순으로 읽으며
/// 차를 보낸다. 날짜·시각을 모르는 사람은 맨 뒤.
List<Map<String, dynamic>> sortedByFlight(
  Iterable<Map<String, dynamic>> rows,
  FlightLeg leg,
) => [...rows]
  ..sort((a, b) {
    for (final key in [legDayKey, legTimeKey]) {
      final c = compareRosterKeys(key(a, leg), key(b, leg), ascending: true);
      if (c != 0) return c;
    }
    return compareForExport(a, b);
  });

/// 그 쪽 비행의 공항 열쇠.
String legAirportKey(Map<String, dynamic> r, FlightLeg leg) =>
    airportKey((r[leg.flightKey] as Map?)?[leg.airportField]);

/// 도착 비행에 넣을 줄인가 — 비행을 적었고, 주최국 사람이 아니다(2026-11).
/// 주최국 사람은 마중이 필요 없다. 섞이면 공항에 보낼 차가 남는다.
/// 서버의 arrival_flight_count 와 같은 규칙이다.
bool arrivalRow(Map<String, dynamic> r, String? hostCountry) =>
    legRow(r, hostCountry, FlightLeg.arrival);

/// 도착 날(yyyy-MM-dd). 모르면 ''.
String arrivalDayKey(Map<String, dynamic> r) => legDayKey(r, FlightLeg.arrival);

/// 그 줄의 도착 공항 열쇠.
String arrivalAirportKey(Map<String, dynamic> r) =>
    legAirportKey(r, FlightLeg.arrival);

/// 이 줄과 **같은 편으로** 오는 사람 수(본인 포함). 동반자의 "같은 비행기"
/// 는 가는 편·오는 편 모두에 걸린다 — 출발에도 같은 수를 쓴다.
int arrivalHeads(Map<String, dynamic> r) {
  var n = 1;
  for (final c in (r['companions'] as List?) ?? const []) {
    if (c is! Map) continue;
    if (c['registersSeparately'] == true) continue;
    // 자기 계정으로도 등록했으면 그 줄에서 센다(companion_cover.js).
    if (c['hasOwnRegistration'] == true) continue;
    if (c['sameFlightAsPrimary'] == false) continue;
    n++;
  }
  return n;
}

/// 함께 등록했지만 **다른 편으로** 오는 동반자 수. 그 사람의 공항·날짜는
/// 적혀 있지 않아(편명만 받는다) 셈에 넣을 수 없다. 숫자로만 알린다.
int otherFlightCompanions(Map<String, dynamic> r) {
  var n = 0;
  for (final c in (r['companions'] as List?) ?? const []) {
    if (c is! Map) continue;
    if (c['registersSeparately'] == true) continue;
    // 자기 계정으로도 등록했으면 그 줄에서 센다(companion_cover.js).
    if (c['hasOwnRegistration'] == true) continue;
    if (c['sameFlightAsPrimary'] == false) n++;
  }
  return n;
}

class ArrivalCount {
  int heads = 0;

  /// 항공권 없이 날짜만 적은 사람(예상).
  int estimated = 0;
  ArrivalCount();
}

class ArrivalTally {
  final int heads;
  final int estimated;
  final int otherFlight;

  /// 공항 → 수. 많은 쪽부터.
  final List<MapEntry<String, ArrivalCount>> byAirport;

  /// 날 → (수, 그날의 공항 → 수). 이른 날부터, 모르는 날은 맨 뒤.
  final List<
    ({String day, ArrivalCount count, List<MapEntry<String, int>> airports})
  >
  byDay;

  const ArrivalTally({
    required this.heads,
    required this.estimated,
    required this.otherFlight,
    required this.byAirport,
    required this.byDay,
  });

  /// [pickedAirports]·[pickedDays] 는 0명이어도 남긴다 — 고른 칩이 사라지면
  /// 되돌릴 길이 없다(_WhoSummary 와 같은 까닭).
  factory ArrivalTally.of(
    Iterable<Map<String, dynamic>> rows, {
    Set<String> pickedAirports = const {},
    Set<String> pickedDays = const {},
    FlightLeg leg = FlightLeg.arrival,
  }) {
    var heads = 0, estimated = 0, other = 0;
    final airports = {for (final k in pickedAirports) k: ArrivalCount()};
    final days = {for (final k in pickedDays) k: ArrivalCount()};
    final dayAirports = <String, Map<String, int>>{};
    for (final r in rows) {
      final n = arrivalHeads(r);
      final est = r[leg.confirmedKey] != true;
      heads += n;
      if (est) estimated += n;
      other += otherFlightCompanions(r);
      final a = legAirportKey(r, leg);
      final d = legDayKey(r, leg);
      final ac = airports.putIfAbsent(a, ArrivalCount.new);
      final dc = days.putIfAbsent(d, ArrivalCount.new);
      ac.heads += n;
      dc.heads += n;
      if (est) {
        ac.estimated += n;
        dc.estimated += n;
      }
      final m = dayAirports.putIfAbsent(d, () => {});
      m[a] = (m[a] ?? 0) + n;
    }
    // 모르는 것('')은 늘 맨 뒤 — 수가 많아도 위에 오면 할 일처럼 보인다.
    int byCount(MapEntry<String, dynamic> a, MapEntry<String, dynamic> b) {
      if (a.key.isEmpty != b.key.isEmpty) return a.key.isEmpty ? 1 : -1;
      final av = a.value is ArrivalCount
          ? (a.value as ArrivalCount).heads
          : a.value as int;
      final bv = b.value is ArrivalCount
          ? (b.value as ArrivalCount).heads
          : b.value as int;
      return bv != av ? bv.compareTo(av) : a.key.compareTo(b.key);
    }

    final dayKeys = days.keys.toList()
      ..sort((a, b) {
        if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
        return a.compareTo(b);
      });
    return ArrivalTally(
      heads: heads,
      estimated: estimated,
      otherFlight: other,
      byAirport: airports.entries.toList()..sort(byCount),
      byDay: [
        for (final d in dayKeys)
          (
            day: d,
            count: days[d]!,
            airports: (dayAirports[d] ?? const <String, int>{}).entries.toList()
              ..sort(byCount),
          ),
      ],
    );
  }
}
