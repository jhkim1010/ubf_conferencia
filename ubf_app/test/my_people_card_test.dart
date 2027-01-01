// 참가자 홈 — 내 방·내 조 단추, 두 번 누르면 함께하는 사람(2026-12).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/retreat/widgets/my_people_card.dart';
import 'package:mana/l10n/app_localizations.dart';

Widget _wrap(Map<String, dynamic>? mine) => MaterialApp(
  locale: const Locale('ko'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: SingleChildScrollView(child: MyPeopleCard(mine: mine)),
  ),
);

Future<void> _twice(WidgetTester tester, Finder f) async {
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 60));
  await tester.tap(f);
  await tester.pumpAndSettle();
}

final _full = {
  'room': {
    'name': '302호',
    'floor': 3,
    'roommates': ['David Kim', 'Joy Kim'],
  },
  'group': {
    'name': '9조',
    'language': 'es',
    'leader': 'Noé Jeong',
    'members': ['André Kim', 'Joseph'],
  },
};

void main() {
  testWidgets('처음에는 방 번호와 조 번호(언어)만, 이름은 접혀 있다', (tester) async {
    await tester.pumpWidget(_wrap(_full));
    await tester.pumpAndSettle();
    expect(find.text('302호 (3층)'), findsOneWidget);
    expect(find.text('9조 (Español)'), findsOneWidget);
    expect(find.text('단추를 두 번 누르면 같이 쓰는 사람·조원이 보입니다'), findsOneWidget);
    expect(find.text('David Kim'), findsNothing);
    expect(find.text('André Kim'), findsNothing);
    // 층·리더는 단추에 싣지 않는다.
    expect(find.textContaining('Noé'), findsNothing);
  });

  testWidgets('두 번 누르면 펼치고 다시 두 번이면 접는다 — 방과 조는 따로', (tester) async {
    await tester.pumpWidget(_wrap(_full));
    await tester.pumpAndSettle();
    await _twice(tester, find.text('302호 (3층)'));
    expect(find.text('David Kim'), findsOneWidget);
    expect(find.text('Joy Kim'), findsOneWidget);
    expect(find.text('André Kim'), findsNothing);

    await _twice(tester, find.text('9조 (Español)'));
    expect(find.text('André Kim'), findsOneWidget);
    expect(find.text('Joseph'), findsOneWidget);

    await _twice(tester, find.text('302호 (3층)'));
    expect(find.text('David Kim'), findsNothing);
    expect(find.text('André Kim'), findsOneWidget);
  });

  testWidgets('한 번 누르기로는 열리지 않는다', (tester) async {
    await tester.pumpWidget(_wrap(_full));
    await tester.pumpAndSettle();
    await tester.tap(find.text('302호 (3층)'));
    await tester.pumpAndSettle();
    expect(find.text('David Kim'), findsNothing);
  });

  testWidgets('조만 있고 방은 아직이면 조 단추만, 혼자면 그렇다고', (tester) async {
    await tester.pumpWidget(
      _wrap({
        'room': null,
        'group': {'name': '2조', 'members': <String>[]},
      }),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bed_outlined), findsNothing);
    // 언어가 없으면 괄호도 없다.
    expect(find.text('2조'), findsOneWidget);
    await _twice(tester, find.text('2조'));
    expect(find.text('아직 같은 조에 배정된 분이 없습니다'), findsOneWidget);
  });

  testWidgets('방도 조도 없으면 아무것도 그리지 않는다', (tester) async {
    await tester.pumpWidget(_wrap({'room': null, 'group': null}));
    expect(find.byType(Row), findsNothing);
    await tester.pumpWidget(_wrap(null));
    expect(find.byType(Row), findsNothing);
  });

  testWidgets('층은 말로, 글자가 섞이면 그대로 — 분반 장소는 단추 밑에', (tester) async {
    await tester.pumpWidget(
      _wrap({
        'room': {'name': 'Hab. 4', 'floor': 'PB', 'roommates': []},
        'group': {
          'name': '2조',
          'language': 'ko',
          'location': 'Salón B',
          'members': [],
        },
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hab. 4 (PB)'), findsOneWidget);
    expect(find.text('분반 장소: Salón B'), findsOneWidget);
  });

  testWidgets('층·장소가 비었으면 붙이지 않는다', (tester) async {
    await tester.pumpWidget(
      _wrap({
        'room': {'name': 'Hab. 4', 'floor': '', 'roommates': []},
        'group': {'name': '2조', 'location': null, 'members': []},
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hab. 4'), findsOneWidget);
    expect(find.textContaining('분반 장소'), findsNothing);
  });
}
