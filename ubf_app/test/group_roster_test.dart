import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/assignment/providers/assignment_provider.dart';
import 'package:mana/features/assignment/screens/assignment_screen.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

// 말씀조 탭 왼쪽의 참석자 전체 명단(2026-12).

Map<String, dynamic> _data() => {
  'groups': [
    {
      'id': 'g1',
      'name': '1조',
      'studyLanguage': 'ko',
      'leader_name': null,
      'members': [
        {
          'registrationId': 'r1',
          'name': '김철수',
          'gender': 'M',
          'age': null,
          'studyLanguages': ['ko'],
          'branch': '서울',
          'country': 'KR',
        },
      ],
    },
    {
      'id': 'g2',
      'name': '2조',
      'studyLanguage': 'es',
      'leader_name': null,
      'members': <Map<String, dynamic>>[],
    },
  ],
  'unassigned': [
    {
      'registrationId': 'r2',
      'name': 'Ana',
      'gender': 'F',
      'age': 25,
      'studyLanguages': ['es'],
      'branch': 'Mendoza',
      'country': 'AR',
      'withIds': <String>[],
    },
  ],
};

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  Map<String, dynamic> Function() data = _data,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        programStatsProvider('p').overrideWith((_) async => null),
        groupAssignmentsProvider('p').overrideWith((_) async => data()),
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
        home: AssignmentScreen(programId: 'p', initialTab: 1),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('넓은 화면: 조에 든 사람까지 모두 보이고, 든 조를 적는다', (tester) async {
    await _pump(tester, width: 1400);
    expect(find.text('참석자 2명'), findsOneWidget);
    // 명단 한 줄 + 오른쪽 조 카드의 칩.
    expect(find.text('김철수'), findsNWidgets(2));
    expect(find.text('Ana (25)'), findsOneWidget);
    expect(find.text('한국어 · 서울 · KR'), findsOneWidget);
    expect(find.text('Español · Mendoza · AR'), findsOneWidget);
    // 미배정 표시와 끌어 놓기 안내.
    expect(find.text('미배정'), findsOneWidget);
    expect(find.text('이름을 조 카드로 끌어다 놓거나, 눌러서 조를 고르세요'), findsOneWidget);
  });

  testWidgets('미배정·배정됨으로 거르고, 지부로 찾는다', (tester) async {
    await _pump(tester, width: 1400);

    await tester.tap(find.text('미배정 1'));
    await tester.pumpAndSettle();
    expect(find.text('Ana (25)'), findsOneWidget);
    expect(find.text('김철수'), findsOneWidget); // 조 카드의 칩만

    await tester.tap(find.text('배정됨 1'));
    await tester.pumpAndSettle();
    expect(find.text('Ana (25)'), findsNothing);
    expect(find.text('김철수'), findsNWidgets(2));

    await tester.tap(find.text('전체 2'));
    await tester.enterText(find.byType(TextField), 'mendoza');
    await tester.pumpAndSettle();
    expect(find.text('Ana (25)'), findsOneWidget);
    expect(find.text('김철수'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('찾는 사람이 없습니다'), findsOneWidget);
  });

  testWidgets('조에 든 사람을 누르면 지금 조에 표시하고 빼기를 준다', (tester) async {
    await _pump(tester, width: 1400);
    await tester.tap(find.text('한국어 · 서울 · KR'));
    await tester.pumpAndSettle();
    expect(find.text('조 선택'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('조에서 빼기'), findsOneWidget);
  });

  testWidgets('미배정자를 누르면 빼기 없이 조만 고른다', (tester) async {
    await _pump(tester, width: 1400);
    await tester.tap(find.text('Ana (25)'));
    await tester.pumpAndSettle();
    expect(find.text('2조 · Español'), findsOneWidget);
    expect(find.text('조에서 빼기'), findsNothing);
  });

  testWidgets('좁은 화면: 미배정부터 보이고 끌어 놓기는 없다', (tester) async {
    await _pump(tester, width: 600);
    expect(find.text('참석자 2명'), findsOneWidget);
    expect(find.text('Ana (25)'), findsOneWidget);
    expect(find.text('김철수'), findsOneWidget); // 조 카드의 칩만
    expect(find.byType(Draggable<Map<String, dynamic>>), findsNothing);
    expect(find.textContaining('끌어다 놓거나'), findsNothing);
  });

  // 조장은 조원 중에서 고른다(2026-12-31). 조원 칩에 별이 붙고, 조장이
  // 없는 조는 이름을 누르면 된다고 알려 준다.
  testWidgets('조장: 고른 사람에 별, 없으면 누르라는 안내', (tester) async {
    await _pump(tester, width: 1400);
    expect(find.text('조장 없음 · 조원 이름을 누르면 조장이 됩니다'), findsOneWidget);
    // 빈 조는 누를 사람이 없으니 안내 없이 「조장 없음」.
    expect(find.text('조장 없음'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(2));
  });

  testWidgets('조장: 고른 사람은 「조장 이름」과 칩의 별로 보인다', (tester) async {
    await _pump(
      tester,
      width: 1400,
      data: () {
        final d = _data();
        final g1 = (d['groups'] as List).first as Map<String, dynamic>;
        g1['leaderRegistrationId'] = 'r1';
        g1['leader_name'] = '김철수';
        return d;
      },
    );
    expect(find.text('조장 김철수'), findsOneWidget);
    expect(find.text('조장 없음 · 조원 이름을 누르면 조장이 됩니다'), findsNothing);
    // 조 줄의 별 둘 + 조장 칩의 별 하나.
    expect(find.byIcon(Icons.star), findsNWidgets(3));
  });
}
