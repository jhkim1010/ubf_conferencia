// 배정 화면의 이름 찾기 — 그 사람이 든 방·조만, 그 방·조 사람은 모두(2026-12).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/assignment/assignment_search.dart';
import 'package:mana/features/assignment/providers/assignment_provider.dart';
import 'package:mana/features/assignment/screens/assignment_screen.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

Map<String, dynamic> _p(String id, String name, {List<Map>? companions}) => {
  'registrationId': id,
  'name': name,
  'gender': 'M',
  'companions': companions ?? const [],
};

final _rooms = {
  'rooms': [
    {
      'id': 'h1',
      'name': 'Hab. 1',
      'capacity': 4,
      'gender': 'M',
      'members': [_p('a', 'Juan Pérez'), _p('b', 'Luis Gómez')],
    },
    {
      'id': 'h2',
      'name': 'Hab. 2',
      'capacity': 4,
      'gender': 'mixed',
      'members': [
        _p(
          'c',
          'Isaac Cho',
          companions: [
            {'name': 'mary Cho'},
          ],
        ),
      ],
    },
  ],
  'unassigned': const [],
};

final _groups = {
  'groups': [
    {
      'id': 'g1',
      'name': '1조',
      'members': [_p('a', 'Juan Pérez'), _p('d', 'Ana Ruiz')],
    },
    {
      'id': 'g2',
      'name': '2조',
      'members': [_p('b', 'Luis Gómez')],
    },
  ],
  'unassigned': const [],
};

Widget _app() => ProviderScope(
  overrides: [
    programStatsProvider.overrideWith((ref, id) async => {'myScopes': null}),
    roomAssignmentsProvider.overrideWith((ref, id) async => _rooms),
    groupAssignmentsProvider.overrideWith((ref, id) async => _groups),
    programChangeRequestsProvider.overrideWith((ref, id) async => const []),
    assignmentsPublishProvider.overrideWith(
      (ref, id) async => {'publishedAt': null},
    ),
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
    home: AssignmentScreen(programId: 'p1'),
  ),
);

bool _chipHit(WidgetTester tester, String name) {
  final chip = tester.widget<Chip>(
    find.ancestor(of: find.text(name), matching: find.byType(Chip)).first,
  );
  return chip.backgroundColor != null;
}

void main() {
  test('악센트·대소문자를 빼고 비교한다', () {
    expect(foldForSearch(' Pérez '), 'perez');
    expect(foldForSearch('MUÑOZ'), 'munoz');
    expect(nameHits(['Juan Pérez'], foldForSearch('perez')), isTrue);
    expect(nameHits(['Juan Pérez'], 'gomez'), isFalse);
    expect(nameHits(const [], ''), isTrue);
  });

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1400, 1000);
    view.devicePixelRatio = 1;
  });
  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('숙소: 이름을 치면 그 사람의 방만, 방 사람은 모두', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.textContaining('Hab. 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'perez');
    await tester.pumpAndSettle();
    expect(find.textContaining('Hab. 1'), findsOneWidget);
    expect(find.textContaining('Hab. 2'), findsNothing);
    // 같은 방의 Luis 도 보이고, 찾은 Juan 만 칠해진다.
    expect(find.text('Luis Gómez'), findsOneWidget);
    expect(_chipHit(tester, 'Juan Pérez'), isTrue);
    expect(_chipHit(tester, 'Luis Gómez'), isFalse);

    // 동반자 이름으로도 찾는다.
    await tester.enterText(find.byType(TextField).first, 'mary');
    await tester.pumpAndSettle();
    expect(find.textContaining('Hab. 2'), findsOneWidget);
    expect(find.textContaining('Hab. 1'), findsNothing);

    // 아무 방에도 없으면 방을 모두 두고 그렇다고 알린다 — 미배정인 사람을
    // 찾았을 때 넣을 방이 보여야 한다.
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('그 이름이 든 방·조가 없어 모두 보여 줍니다'), findsOneWidget);
    expect(find.textContaining('Hab. 1'), findsOneWidget);
    expect(find.textContaining('Hab. 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    expect(find.textContaining('Hab. 1'), findsOneWidget);
    expect(find.textContaining('Hab. 2'), findsOneWidget);
  });

  testWidgets('말씀조: 명단의 찾기가 조 카드도 거른다', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('말씀조'));
    await tester.pumpAndSettle();
    expect(find.text('2조'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'perez');
    await tester.pumpAndSettle();
    // 오른쪽에는 1조만, 1조의 Ana 도 보인다.
    expect(find.text('2조'), findsNothing);
    expect(find.text('Ana Ruiz'), findsOneWidget);
    expect(_chipHit(tester, 'Ana Ruiz'), isFalse);
  });
}
