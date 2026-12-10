import 'package:flutter/material.dart' show TimeOfDay;

/// 항공편 예정 시각을 날짜와 시:분으로 나누고 다시 합친다 (2026-12)
///
/// 저장 꼴은 **공항 현지 시각 그대로, 시간대 없이** 적은 문자열이다
/// (예: `2027-01-21T10:40:00.000`). 관리자 편집 창(travel_edit_dialog)과
/// 명단·요약 화면이 모두 앞 16 글자를 잘라 읽는다. DateTime.parse 로
/// 통째로 읽으면 'Z' 가 붙은 값이 기기 시간대로 바뀌어 날짜가 밀린다.
///
/// **자정(00:00)은 "시각을 모름" 이다.** 달력으로 날짜만 고른 사람이
/// 그렇게 저장된다. 그래서 자정을 시각으로 되살리지 않는다.
///
/// 등록 화면의 시각 칸은 이것이 생기기 전까지 저장되지 않았다 — 칸에 적은
/// 글자를 저장 코드가 읽지 않았다. 운영 DB 도착 50건 중 45건이 자정이었다.
class FlightMoment {
  const FlightMoment(this.date, this.time);

  /// 날짜(시:분은 0). 없으면 null.
  final DateTime? date;

  /// 시:분. 모르면 null.
  final TimeOfDay? time;

  static const empty = FlightMoment(null, null);

  /// 저장된 문자열을 나눈다. 꼴이 맞지 않으면 [empty].
  static FlightMoment parse(Object? raw) {
    final s = raw?.toString() ?? '';
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(s)) return empty;
    final date = DateTime(
      int.parse(s.substring(0, 4)),
      int.parse(s.substring(5, 7)),
      int.parse(s.substring(8, 10)),
    );
    final t = RegExp(r'^.{10}T(\d{2}):(\d{2})').firstMatch(s);
    if (t == null || (t.group(1) == '00' && t.group(2) == '00')) {
      return FlightMoment(date, null);
    }
    return FlightMoment(
      date,
      TimeOfDay(hour: int.parse(t.group(1)!), minute: int.parse(t.group(2)!)),
    );
  }

  /// 항공편 조회 결과. 조회 서비스는 현지 시각에 +00:00 을 붙여 주므로
  /// 기기 시간대로 바꾸지 않고 적힌 숫자를 그대로 쓴다.
  static FlightMoment fromLookup(DateTime? at) {
    if (at == null) return empty;
    return FlightMoment(
      DateTime(at.year, at.month, at.day),
      TimeOfDay(hour: at.hour, minute: at.minute),
    );
  }

  /// 저장할 문자열. 날짜가 없으면 null, 시각이 없으면 자정.
  String? toStorage() {
    final d = date;
    if (d == null) return null;
    final t = time ?? const TimeOfDay(hour: 0, minute: 0);
    return DateTime(d.year, d.month, d.day, t.hour, t.minute).toIso8601String();
  }
}
