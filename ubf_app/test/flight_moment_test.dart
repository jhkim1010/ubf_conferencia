import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/core/utils/flight_moment.dart';

void main() {
  test('날짜와 시각을 합쳐 현지 시각 그대로 적는다', () {
    const m = FlightMoment(null, null);
    expect(m.toStorage(), isNull);
    expect(
      FlightMoment(
        DateTime(2027, 1, 21),
        const TimeOfDay(hour: 10, minute: 40),
      ).toStorage(),
      '2027-01-21T10:40:00.000',
    );
  });

  test('시각을 모르면 자정으로 적고, 자정은 다시 "모름" 으로 읽는다', () {
    final s = FlightMoment(DateTime(2027, 1, 20), null).toStorage();
    expect(s, '2027-01-20T00:00:00.000');
    final back = FlightMoment.parse(s);
    expect(back.date, DateTime(2027, 1, 20));
    expect(back.time, isNull);
  });

  test('저장된 값을 되읽으면 같은 날짜·시각이다', () {
    final m = FlightMoment.parse('2027-01-21T10:40:00.000');
    expect(m.date, DateTime(2027, 1, 21));
    expect(m.time, const TimeOfDay(hour: 10, minute: 40));
    expect(m.toStorage(), '2027-01-21T10:40:00.000');
  });

  test('Z 가 붙어도 시간대로 바꾸지 않는다 — 날짜가 밀리지 않게', () {
    final m = FlightMoment.parse('2027-01-21T23:30:00.000Z');
    expect(m.date, DateTime(2027, 1, 21));
    expect(m.time, const TimeOfDay(hour: 23, minute: 30));
  });

  test('조회 결과는 적힌 숫자 그대로 쓴다', () {
    final m = FlightMoment.fromLookup(DateTime.utc(2027, 1, 19, 6, 5));
    expect(m.toStorage(), '2027-01-19T06:05:00.000');
  });

  test('꼴이 안 맞으면 비어 있다', () {
    expect(FlightMoment.parse('').date, isNull);
    expect(FlightMoment.parse(null).date, isNull);
    expect(FlightMoment.parse('내일').date, isNull);
  });
}
