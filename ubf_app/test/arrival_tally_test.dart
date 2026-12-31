import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mana/core/utils/arrival_tally.dart';
import 'package:mana/features/dashboard/screens/roster_table_screen.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

// 도착 비행 표 왼쪽의 셈 — 공항별·날짜별 도착 인원.

Map<String, dynamic> _p(
  String name, {
  String? airport,
  String? when,
  bool confirmed = true,
  String country = 'BR',
  List<Map<String, dynamic>> companions = const [],
}) => {
  'id': name,
  'real_name': name,
  'country': country,
  'submitted': true,
  'arrival_confirmed': confirmed,
  // 편명을 넣어 둔다 — 표의 편명 칸이 공항만 적힌 "EZE" 가 되면 왼쪽의
  // 공항 단추와 글자가 같아 찾을 수 없다(실제 명단에는 편명이 있다).
  'arrival_flight': {
    'flight_no': 'XX$name',
    'arrival_airport': ?airport,
    'scheduled_arrival': ?when,
  },
  'companions': companions,
};

final _people = [
  _p('Ana', airport: 'ezeiza', when: '2027-01-20T00:00'),
  _p(
    'Bruno',
    airport: 'EZE',
    when: '2027-01-20T09:30',
    companions: [
      {'name': 'Kid', 'registersSeparately': false},
      // 따로 등록한 사람은 자기 줄이 있다 — 세지 않는다.
      {'name': 'Own', 'registersSeparately': true},
      // 자기 계정으로도 등록함 — 그 줄에서 센다(companion_cover.js).
      {'name': 'Dup', 'registersSeparately': false, 'hasOwnRegistration': true},
      // 다른 편 — 공항·날을 모른다.
      {
        'name': 'Late',
        'registersSeparately': false,
        'sameFlightAsPrimary': false,
      },
    ],
  ),
  _p('Caio', airport: 'Buenos Aires ( AEP)', when: '2027-01-21T00:00'),
  _p('Dani', confirmed: false, when: '2027-01-21T00:00'),
  _p('Eva', confirmed: false),
];

/// 주최국(아르헨티나) 사람 — 도착 비행 표에서 빠진다.
final _host = _p(
  'Hugo',
  airport: 'EZE',
  when: '2027-01-20T08:00',
  country: 'AR',
);

void main() {
  test('공항 이름은 IATA 세 글자로 모은다', () {
    expect(airportKey('ezeiza'), 'EZE');
    expect(airportKey(' EZE '), 'EZE');
    expect(airportKey('Ministro Pistarini'), 'EZE');
    expect(airportKey('Buenos Aires ( AEP)'), 'AEP');
    expect(airportKey('Aeroparque Jorge Newbery'), 'AEP');
    expect(airportKey('aep'), 'AEP');
    expect(airportKey('GRU São Paulo'), 'GRU');
    expect(airportKey('Córdoba'), 'Córdoba');
    expect(airportKey(null), '');
    expect(airportKey('  '), '');
  });

  test('사람 수 — 같은 편 동반자는 넣고, 따로 등록·다른 편은 뺀다', () {
    final t = ArrivalTally.of(_people);
    expect(t.heads, 6); // Ana 1 + Bruno 2 + Caio 1 + Dani 1 + Eva 1
    expect(t.estimated, 2);
    expect(t.otherFlight, 1);

    expect(
      [for (final e in t.byAirport) '${e.key}:${e.value.heads}'],
      [
        'EZE:3',
        'AEP:1',
        ':2', // 모르는 것은 맨 뒤
      ],
    );
    expect(
      [for (final d in t.byDay) '${d.day}:${d.count.heads}'],
      ['2027-01-20:3', '2027-01-21:2', ':1'],
    );
    final jan21 = t.byDay[1];
    expect(jan21.count.estimated, 1);
    expect(
      [for (final a in jan21.airports) '${a.key}:${a.value}'],
      ['AEP:1', ':1'],
    );
  });

  test('주최국 사람은 도착 비행에서 뺀다', () {
    final program = {'program_type': 'international', 'host_country': 'AR'};
    expect(arrivalRow(_host, hostCountryOf(program)), isFalse);
    expect(arrivalRow(_people.first, hostCountryOf(program)), isTrue);
    // 국내 수양회면 아무도 빼지 않는다.
    expect(arrivalRow(_host, hostCountryOf({'program_type': 'local'})), isTrue);
  });

  test('고른 칩은 0명이어도 남는다', () {
    final t = ArrivalTally.of(const [], pickedAirports: {'GRU'});
    expect(t.byAirport.single.key, 'GRU');
    expect(t.byAirport.single.value.heads, 0);
  });

  testWidgets('도착 비행 표: 왼쪽에 셈, 공항을 누르면 표가 걸러진다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          programRegistrationsProvider(
            'p1',
          ).overrideWith((_) async => [..._people, _host]),
          programByIdProvider('p1').overrideWith(
            (_) async => {
              'name': 'T',
              'currency': 'USD',
              'program_type': 'international',
              'host_country': 'AR',
            },
          ),
          programStatsProvider('p1').overrideWith((_) async => {}),
        ],
        child: const MaterialApp(
          locale: Locale('ko'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: RosterTableScreen(programId: 'p1', view: RosterView.arrival),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('도착 인원'), findsOneWidget);
    expect(find.text('공항별'), findsOneWidget);
    expect(find.text('날짜별'), findsOneWidget);
    expect(find.text('EZE'), findsOneWidget);
    expect(find.text('공항 미기재'), findsOneWidget);
    expect(find.textContaining('EZE 3'), findsOneWidget); // 1월 20일 줄
    expect(find.textContaining('다른 편'), findsOneWidget);
    expect(find.text('5건 · 6명'), findsOneWidget); // Hugo(주최국)는 빠진다
    // 인원 칸은 없앴다(2026-12) — 한 줄이 한 사람이다.
    expect(find.text('인원'), findsNothing);
    expect(find.text('Hugo'), findsNothing);

    await tester.tap(find.text('EZE'));
    await tester.pumpAndSettle();
    expect(find.text('2건 · 3명'), findsOneWidget); // Ana 1 + Bruno 가족 2
    expect(find.text('전체 보기'), findsOneWidget);

    await tester.tap(find.text('전체 보기'));
    await tester.pumpAndSettle();
    expect(find.text('5건 · 6명'), findsOneWidget);
  });

  test('엑셀 줄 순서 — 날짜 → 시각, 같으면 나라 → 이름, 모르는 것은 맨 뒤', () {
    Map<String, dynamic> dep(String name, String when) => {
      'real_name': name,
      'country': 'BR',
      'departure_flight': {'scheduled_departure': when},
    };
    final rows = [
      _p('Zeca', when: '2027-01-21T13:55'),
      _p('Nodate'),
      _p('Ana', when: '2027-01-21T13:55'),
      _p('Onlyday', when: '2027-01-20T00:00'),
      _p('Early', when: '2027-01-21T07:35'),
      _p('First', when: '2027-01-19T18:35', country: 'BO'),
    ];
    expect(sortedByFlight(rows, FlightLeg.arrival).map((r) => r['real_name']), [
      'First',
      'Onlyday',
      'Early',
      'Ana',
      'Zeca',
      'Nodate',
    ]);
    expect(
      sortedByFlight([
        dep('B', '2027-01-25T10:00'),
        dep('A', '2027-01-24T22:00'),
      ], FlightLeg.departure).map((r) => r['real_name']),
      ['A', 'B'],
    );
  });
}
