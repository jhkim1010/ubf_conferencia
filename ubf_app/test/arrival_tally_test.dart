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
  List<Map<String, dynamic>> companions = const [],
}) => {
  'id': name,
  'real_name': name,
  'country': 'BR',
  'submitted': true,
  'arrival_confirmed': confirmed,
  'arrival_flight': {'arrival_airport': ?airport, 'scheduled_arrival': ?when},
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
          programRegistrationsProvider('p1').overrideWith((_) async => _people),
          programByIdProvider(
            'p1',
          ).overrideWith((_) async => {'name': 'T', 'currency': 'USD'}),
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
    expect(find.text('5건'), findsOneWidget);

    await tester.tap(find.text('EZE'));
    await tester.pumpAndSettle();
    expect(find.text('2건'), findsOneWidget);
    expect(find.text('전체 보기'), findsOneWidget);

    await tester.tap(find.text('전체 보기'));
    await tester.pumpAndSettle();
    expect(find.text('5건'), findsOneWidget);
  });
}
