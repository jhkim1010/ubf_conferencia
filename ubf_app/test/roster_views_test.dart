import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mana/features/dashboard/screens/roster_table_screen.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

// 참가자 화면 하나에서 전체·도착·출발·입금·식사를 단추로 바꾼다(2026-11).

Map<String, dynamic> _p(
  String id,
  String name,
  String country, {
  Map<String, dynamic>? arr,
  Map<String, dynamic>? dep,
  List<Map<String, dynamic>> companions = const [],
  String? food,
  int age = 40,
  List<String>? langs,
}) => {
  'id': id,
  'real_name': name,
  'country': country,
  'gender': 'M',
  'age': age,
  'submitted': true,
  'amount_due': 450,
  'payment': {'status': null, 'amount': null},
  'arrival_flight': ?arr,
  'arrival_confirmed': arr != null,
  'departure_flight': ?dep,
  'departure_confirmed': dep != null,
  'companions': companions,
  'food_requirements': ?food,
  'study_languages': ?langs,
};

final _people = [
  _p(
    'r1',
    'Paulo',
    'BR',
    arr: {
      'flight_no': 'LA8140',
      'arrival_airport': 'EZE',
      'scheduled_arrival': '2027-01-20T09:30',
    },
    dep: {
      'flight_no': 'LA8141',
      'departure_airport': 'AEP',
      'scheduled_departure': '2027-01-27T14:00',
    },
    companions: [
      {'name': 'Rita', 'gender': 'F', 'registersSeparately': false},
    ],
    langs: ['pt', 'es'],
  ),
  _p(
    'r2',
    'Carlos',
    'CL',
    arr: {
      'flight_no': 'LA441',
      'arrival_airport': 'AEP',
      'scheduled_arrival': '2027-01-21T11:10',
    },
    dep: {
      'flight_no': 'LA442',
      'departure_airport': 'AEP',
      'scheduled_departure': '2027-01-28T12:40',
    },
    food: 'Vegetariano',
  ),
  // 주최국 — 도착·출발에서 빠진다.
  _p(
    'r3',
    'Hugo',
    'AR',
    arr: {
      'flight_no': 'AR1',
      'arrival_airport': 'AEP',
      'scheduled_arrival': '2027-01-21T08:00',
    },
    dep: {
      'flight_no': 'AR2',
      'departure_airport': 'AEP',
      'scheduled_departure': '2027-01-28T08:00',
    },
  ),
];

Future<void> _open(
  WidgetTester tester,
  RosterView view, {
  List<Map<String, dynamic>>? people,
  Size size = const Size(1600, 1200),
  Map<String, dynamic> stats = const {},
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        programRegistrationsProvider(
          'p1',
        ).overrideWith((_) async => people ?? _people),
        programByIdProvider('p1').overrideWith(
          (_) async => {
            'name': 'T',
            'currency': 'USD',
            'program_type': 'international',
            'host_country': 'AR',
          },
        ),
        programStatsProvider('p1').overrideWith((_) async => stats),
        // 식사 제한 판정은 서버가 한다 — id 만 준다.
        programMealsProvider('p1').overrideWith(
          (_) async => {
            'people': [
              {'id': 'r2', 'real_name': 'Carlos'},
            ],
          },
        ),
      ],
      child: MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: RosterTableScreen(programId: 'p1', view: view),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 칩 글자(나라 칩 등)는 "이름  수" 한 덩어리다.
Finder _chip(String label, int n) => find.byWidgetPredicate(
  (w) => w is RichText && w.text.toPlainText() == '$label  $n',
);

Future<void> _tapView(WidgetTester tester, String startsWith) async {
  await tester.tap(
    find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').startsWith(startsWith),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('보기 단추마다 수가 붙는다', (tester) async {
    await _open(tester, RosterView.all);
    expect(find.text('전체  4명'), findsOneWidget); // Paulo+Rita, Carlos, Hugo
    expect(find.text('도착  3명'), findsOneWidget); // Hugo(주최국) 빠짐
    expect(find.text('출발  3명'), findsOneWidget);
    expect(find.text('입금  3건'), findsOneWidget);
    expect(find.text('식사  1건'), findsOneWidget);
    expect(find.text('3건 · 4명'), findsOneWidget);
  });

  testWidgets('나라를 고른 채 출발로 넘어가면 그 나라의 출발만', (tester) async {
    await _open(tester, RosterView.all);
    await tester.tap(_chip('Brazil', 2));
    await tester.pumpAndSettle();
    expect(find.text('1건 · 2명'), findsOneWidget);

    await _tapView(tester, '출발');
    // 출발 보기 — Brazil 거르기가 남아 Paulo 가족만, 출발 인원·공항이 나온다.
    expect(find.text('1건 · 2명'), findsOneWidget);
    expect(find.text('출발 인원'), findsOneWidget);
    // 항공편은 날짜 · 시각 · 편명 세 칸이다(2026-12).
    expect(find.text('출발 날짜'), findsOneWidget);
    expect(find.text('출발 시각'), findsOneWidget);
    // 한 사람 한 줄(2026-12) — 함께 등록한 Rita 도 자기 줄이 있다.
    expect(find.textContaining('LA8141'), findsNWidgets(2));
    expect(find.textContaining('↳ Rita'), findsOneWidget);
    expect(find.textContaining('주최국(Argentina) 1건'), findsOneWidget);
    expect(find.text('Hugo'), findsNothing);
  });

  testWidgets('전체 명단에 공부 언어 칸 — 주 언어가 앞, 동반자는 대표자의 것', (tester) async {
    await _open(tester, RosterView.all);
    expect(find.text('공부 언어'), findsOneWidget);
    // Paulo 와, 그 줄을 물려받는 Rita.
    expect(find.text('Português · Español'), findsNWidgets(2));

    // 다른 보기에는 없다 — 각자 볼 것이 따로 있다.
    await _tapView(tester, '출발');
    expect(find.text('공부 언어'), findsNothing);
  });

  testWidgets('공부 언어는 콤보 상자로 고친다 — 등록한 사람 줄에만, 등록 담당만', (tester) async {
    await _open(tester, RosterView.all);
    final combos = find.byWidgetPredicate((w) => w is DropdownButton<String>);
    // Paulo · Carlos · Hugo 의 줄. 동반자 Rita 는 Paulo 것을 따르므로 없다.
    expect(combos, findsNWidgets(3));
    // 여럿 고른 Paulo 는 고른 것이 없고, 지금 값을 흐리게 보여 준다.
    final paulo = tester.widget<DropdownButton<String>>(combos.first);
    expect(paulo.value, isNull);
    expect(find.text('Português · Español'), findsNWidgets(2));
    // 누르면 네 언어가 펼쳐진다.
    await tester.tap(combos.first);
    await tester.pumpAndSettle();
    for (final l in ['한국어', 'English', 'Español', 'Português']) {
      expect(find.text(l), findsWidgets);
    }
  });

  testWidgets('등록 담당이 아니면 공부 언어는 글로만 보인다', (tester) async {
    await _open(
      tester,
      RosterView.all,
      stats: {
        'myScopes': ['ledger'],
      },
    );
    expect(
      find.byWidgetPredicate((w) => w is DropdownButton<String>),
      findsNothing,
    );
    expect(find.text('Português · Español'), findsNWidgets(2));
  });

  testWidgets('전체 명단에 분반·숙소 칸 — 동반자는 자기 것', (tester) async {
    final people = [
      {
        ..._people[0],
        'study_group_name': '3조',
        'room_name': '302호',
        'companions': [
          {
            'id': 'c1',
            'name': 'Rita',
            'gender': 'F',
            'registersSeparately': false,
            'studyGroupName': 'Niños',
            'roomName': '302호',
          },
        ],
      },
      _people[1],
      _people[2],
    ];
    await _open(tester, RosterView.all, people: people);
    expect(find.text('분반'), findsOneWidget);
    expect(find.text('숙소'), findsOneWidget);
    expect(find.text('3조'), findsOneWidget);
    // Rita 는 대표자의 조가 아니라 자기 조, 방은 같은 방.
    expect(find.text('Niños'), findsOneWidget);
    expect(find.text('302호'), findsNWidgets(2));

    await _tapView(tester, '출발');
    expect(find.text('분반'), findsNothing);
  });

  testWidgets('프리미엄 방을 고른 사람은 이름 앞에 * — 동반자 줄에는 없다', (tester) async {
    final people = [
      {
        ..._people[0],
        'fee_tier': 'premium',
        'companions': [
          {
            'id': 'c1',
            'name': 'Rita',
            'gender': 'F',
            'registersSeparately': false,
          },
        ],
      },
      {..._people[1], 'fee_tier': 'basic'},
      _people[2],
    ];
    await _open(tester, RosterView.all, people: people);
    expect(find.textContaining('* Paulo'), findsOneWidget);
    // * 가 붙은 이름은 Paulo 하나뿐이다.
    expect(find.textContaining(RegExp(r'^\* ')), findsOneWidget);
    expect(find.textContaining(RegExp(r'^↳ Rita')), findsOneWidget);
  });

  testWidgets('식사 보기는 서버가 고른 사람을 같은 명단에서 보여 준다', (tester) async {
    await _open(tester, RosterView.meals);
    expect(find.text('1건'), findsOneWidget);
    expect(find.textContaining('Vegetariano'), findsOneWidget);
    // 같은 명단의 줄이라 고치기·취소 아이콘이 있다.
    expect(find.byTooltip('참석 취소'), findsOneWidget);
  });

  testWidgets('도착에서 고른 공항은 출발로 넘어가면 풀린다', (tester) async {
    await _open(tester, RosterView.arrival);
    await tester.tap(find.text('EZE'));
    await tester.pumpAndSettle();
    expect(find.text('1건 · 2명'), findsOneWidget);
    await _tapView(tester, '출발');
    expect(find.text('2건 · 3명'), findsOneWidget);
  });

  testWidgets('가로 스크롤 막대가 늘 보이고, 표가 옆으로 밀린다', (tester) async {
    await _open(tester, RosterView.all);
    // 좁은 창 — 표가 화면보다 넓다.
    tester.view.physicalSize = const Size(700, 900);
    await tester.pumpAndSettle();

    final bar = tester.widget<Scrollbar>(
      find.byWidgetPredicate(
        (w) => w is Scrollbar && w.thumbVisibility == true,
      ),
    );
    final h = bar.controller!;
    expect(h.position.axis, Axis.horizontal);
    expect(h.position.maxScrollExtent, greaterThan(0));
    // 막대는 표 상자의 바닥에 붙는다 — 화면 안에 있다.
    final barBox = tester.getRect(find.byWidget(bar));
    expect(barBox.bottom, lessThanOrEqualTo(900));

    await tester.drag(find.textContaining('Carlos'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(h.offset, greaterThan(0));
  });

  testWidgets('공부 언어별 칩 — 동반자는 대표자 것, 안 고른 사람은 맨 뒤, 누르면 걸러진다', (tester) async {
    await _open(
      tester,
      RosterView.all,
      people: [
        _p(
          'a',
          'Ana',
          'BR',
          langs: ['es'],
          companions: [
            {
              'name': 'Rui',
              'gender': 'M',
              'age': 40,
              'registersSeparately': false,
            },
          ],
        ),
        _p('b', 'Bia', 'BR', langs: ['ko']),
        _p('c', 'Caio', 'BR', langs: ['ko', 'es']),
        _p('d', 'Davi', 'BR'),
      ],
    );
    expect(find.text('공부 언어별'), findsOneWidget);
    expect(_chip('Español', 2), findsOneWidget); // Ana + 동반자 Rui
    expect(_chip('한국어', 1), findsOneWidget);
    expect(_chip('한국어 · Español', 1), findsOneWidget);
    expect(_chip('미기재', 1), findsOneWidget);

    await tester.tap(_chip('Español', 2));
    await tester.pumpAndSettle();
    expect(find.text('1건 · 2명'), findsOneWidget);
    expect(find.text('Bia'), findsNothing);
  });

  testWidgets('나이는 10살 단위로 — 아이와 청소년, 70대와 80대가 갈린다', (tester) async {
    await _open(
      tester,
      RosterView.all,
      people: [
        _p('a', 'Ana', 'BR', age: 5),
        _p('b', 'Bia', 'BR', age: 15),
        _p('c', 'Caio', 'BR', age: 19),
        _p('d', 'Davi', 'BR', age: 75),
        _p('e', 'Edu', 'BR', age: 85),
        _p('f', 'Fabi', 'BR', age: 0),
      ],
    );
    expect(_chip('10세 미만', 1), findsOneWidget);
    expect(_chip('10대', 2), findsOneWidget);
    expect(_chip('70대', 1), findsOneWidget);
    expect(_chip('80대', 1), findsOneWidget);
    expect(find.textContaining('20세 미만'), findsNothing);
    expect(find.textContaining('70세 이상'), findsNothing);
  });

  testWidgets('표는 샀는데 시각을 모르는 사람은 빨갛게 — 편명이 없으면 아니다', (tester) async {
    await _open(
      tester,
      RosterView.arrival,
      people: [
        ..._people,
        _p(
          'r4',
          'Bought',
          'PE',
          arr: {
            'flight_no': 'LA2977',
            'arrival_airport': 'EZE',
            'scheduled_arrival': '2027-01-21T00:00:00.000',
          },
        ),
        _p(
          'r5',
          'NoTicket',
          'CL',
          arr: {'scheduled_arrival': '2027-01-21T00:00:00.000'},
        ),
      ],
    );
    Color? colorOf(Finder f) => tester.widget<Text>(f).style?.color;
    final unknown = find.text('시각 미정');
    expect(unknown, findsNWidgets(2));
    final red = Colors.red.shade700;
    final reds = [for (final e in unknown.evaluate()) (e.widget as Text).style];
    expect(reds.where((s) => s?.color == red).length, 1);
    expect(
      reds.firstWhere((s) => s?.color == red)?.fontWeight,
      FontWeight.w700,
    );
    expect(colorOf(find.textContaining('Bought')), red);
    expect(colorOf(find.textContaining('NoTicket')), isNot(red));
    expect(colorOf(find.textContaining('Paulo').first), isNot(red));
  });

  testWidgets('도착 표에는 맞이·픽업·수양회 이전 숙소 칸이 있고, 그 자리에서 적는다', (tester) async {
    final people = [
      {
        ..._people[0],
        'arrival_greeter': 'Ana',
        'arrival_pickup_by': 'Juan',
        'arrival_lodging': 'Hotel Sol',
        'after_retreat_lodging': 'Casa Luz',
      },
      ..._people.skip(1),
    ];
    await _open(tester, RosterView.arrival, people: people);
    expect(find.text('맞이'), findsOneWidget);
    expect(find.text('픽업'), findsOneWidget);
    expect(find.text('수양회 이전 숙소'), findsOneWidget);
    // 수양회 이후 숙소는 출발 표에만 있다.
    expect(find.text('수양회 이후 숙소'), findsNothing);
    expect(find.text('Casa Luz'), findsNothing);
    // 동반자 Rita 의 줄도 가족의 것을 함께 보인다.
    expect(find.text('Ana'), findsNWidgets(2));
    expect(find.text('Juan'), findsNWidgets(2));
    expect(find.text('Hotel Sol'), findsNWidgets(2));
    // 아직 안 적은 Carlos 는 세 칸 모두 "눌러서 적기".
    expect(find.text('눌러서 적기'), findsNWidgets(3));

    // 누르면 편집 창이 아니라 그 칸이 글칸이 된다.
    final field = find.descendant(
      of: find.byType(DataTable),
      matching: find.byType(TextField),
    );
    expect(field, findsNothing);
    await tester.ensureVisible(find.text('Juan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juan').first);
    await tester.pumpAndSettle();
    expect(field, findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.widget<TextField>(field).controller!.text, 'Juan');
    // 바꾸지 않고 Enter — 저장 없이 닫힌다.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(field, findsNothing);

    await _tapView(tester, '출발');
    expect(find.text('맞이'), findsNothing);
    expect(find.text('픽업'), findsNothing);
    expect(find.text('수양회 이전 숙소'), findsNothing);
    expect(find.text('Casa Luz'), findsNWidgets(2));
  });

  testWidgets('출발 표에는 수양회 이후 숙소·공항까지·특이사항 칸이 있고, 그 자리에서 적는다', (tester) async {
    final people = [
      {
        ..._people[0],
        'after_retreat_lodging': 'Hotel Sol',
        'departure_driver': 'Pedro',
        'departure_note': 'Sale de madrugada',
      },
      ..._people.skip(1),
    ];
    await _open(tester, RosterView.departure, people: people);
    expect(find.text('수양회 이후 숙소'), findsOneWidget);
    expect(find.text('공항까지'), findsOneWidget);
    expect(find.text('특이사항'), findsOneWidget);
    expect(find.text('맞이'), findsNothing);
    expect(find.text('수양회 이전 숙소'), findsNothing);
    // 동반자 Rita 의 줄에도 보인다.
    expect(find.text('Hotel Sol'), findsNWidgets(2));
    expect(find.text('Pedro'), findsNWidgets(2));
    expect(find.text('Sale de madrugada'), findsNWidgets(2));
    expect(find.text('눌러서 적기'), findsNWidgets(3));

    final field = find.descendant(
      of: find.byType(DataTable),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(find.text('Sale de madrugada').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sale de madrugada').first);
    await tester.pumpAndSettle();
    expect(field, findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      tester.widget<TextField>(field).controller!.text,
      'Sale de madrugada',
    );
  });

  testWidgets('함께 등록한 가족은 각자 한 줄 — 돈·취소는 등록한 사람 줄에만', (tester) async {
    await _open(tester, RosterView.all);
    // Paulo · Rita · Carlos · Hugo — 등록 3건, 사람 4명, 줄 4개.
    expect(find.text('3건 · 4명'), findsOneWidget);
    expect(find.textContaining('↳ Rita'), findsOneWidget);
    // 누구의 동반인지는 적지 않는다 — 바로 위 줄이 그 사람이다.
    expect(find.textContaining('Paulo의 동반'), findsNothing);
    // Paulo 줄에 "＋ Rita" 를 붙이지 않는다 — 바로 아래 줄에 있다.
    expect(find.textContaining('＋ Rita'), findsNothing);
    expect(find.byTooltip('참석 취소'), findsNWidgets(3));
  });

  testWidgets('폰에서는 도착·출발을 한 사람 한 카드로, 모든 칸을 위아래로 보인다', (tester) async {
    final people = [
      {
        ..._people[0],
        'arrival_greeter': 'Ana',
        'arrival_lodging': 'Hotel Sol',
        'after_retreat_lodging': 'Casa Luz',
        'departure_driver': 'Pedro',
        'departure_note': 'Sale de madrugada',
      },
      ..._people.skip(1),
    ];
    await _open(
      tester,
      RosterView.departure,
      people: people,
      size: const Size(400, 900),
    );
    // 표가 아니라 카드다.
    expect(find.byType(DataTable), findsNothing);
    // Paulo · Rita · Carlos — 주최국 Hugo 는 빠진다.
    expect(find.byType(Card), findsAtLeastNWidgets(3));
    // 옆으로 밀지 않아도 출발 칸이 다 보인다.
    for (final label in ['수양회 이후 숙소', '공항까지', '특이사항']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.text('Casa Luz'), findsNWidgets(2));
    expect(find.text('Pedro'), findsNWidgets(2));
    expect(find.textContaining('LA8141'), findsWidgets);
    expect(find.text('맞이'), findsNothing);
    expect(find.text('Hotel Sol'), findsNothing);

    // 카드에서도 그 자리에서 적는다 — 편집 창이 뜨지 않는다.
    final cardField = find.descendant(
      of: find.byType(Card),
      matching: find.byType(TextField),
    );
    expect(cardField, findsNothing);
    await tester.tap(find.text('Pedro').first);
    await tester.pumpAndSettle();
    expect(cardField, findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    // 도착으로 바꾸면 도착 칸.
    await _tapView(tester, '도착');
    expect(find.text('맞이'), findsWidgets);
    expect(find.text('수양회 이전 숙소'), findsWidgets);
    expect(find.text('Ana'), findsNWidgets(2));
    expect(find.text('Hotel Sol'), findsNWidgets(2));
    expect(find.text('공항까지'), findsNothing);
  });
}
