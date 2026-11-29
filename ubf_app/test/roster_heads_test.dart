import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mana/features/dashboard/screens/roster_table_screen.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

// 전체 참가자 표 왼쪽의 셈은 사람 수다 — 함께 오는 동반자를 넣는다.

final _people = <Map<String, dynamic>>[
  {
    'id': 'r1',
    'real_name': 'Paulo',
    'country': 'BR',
    'gender': 'M',
    'age': 40,
    'submitted': true,
    'amount_due': 100,
    'payment': {'status': null, 'amount': null},
    'companions': [
      {'name': 'Rita', 'gender': 'F', 'age': 38, 'registersSeparately': false},
      {'name': 'Bebe', 'age': 3, 'registersSeparately': false},
      // 따로 등록 — 자기 줄(r2)이 있으므로 여기서 세지 않는다.
      {'name': 'Ana', 'registersSeparately': true},
      // 함께 등록했지만 자기 계정으로도 등록함(서버가 표시) — 그 줄에서 센다.
      {
        'name': 'Ana',
        'gender': 'F',
        'registersSeparately': false,
        'hasOwnRegistration': true,
      },
    ],
  },
  {
    'id': 'r2',
    'real_name': 'Ana',
    'country': 'AR',
    'gender': 'F',
    'age': 25,
    'submitted': true,
    'amount_due': 100,
    'payment': {'status': null, 'amount': null},
  },
];

Future<void> _open(WidgetTester tester) async {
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
        home: RosterTableScreen(programId: 'p1', view: RosterView.all),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 칩의 수. 칩은 "이름  수" 한 덩어리 글자다.
Finder _chip(String label, int n) => find.byWidgetPredicate(
  (w) => w is RichText && w.text.toPlainText() == '$label  $n',
);

void main() {
  testWidgets('총 참가 희망자와 칩은 동반자까지 센다', (tester) async {
    await _open(tester);

    expect(find.text('2건'), findsOneWidget); // 표는 등록 줄
    expect(find.text('4명'), findsOneWidget); // Paulo + Rita + Bebe + Ana
    expect(find.text('등록 2건 · 함께 오는 동반자 2명'), findsOneWidget);
    expect(_chip('Brazil', 3), findsOneWidget); // 동반자는 대표자 나라
    expect(_chip('Argentina', 1), findsOneWidget);
    expect(_chip('남', 1), findsOneWidget);
    expect(_chip('여', 2), findsOneWidget);
    expect(_chip('미기재', 1), findsOneWidget); // Bebe 는 성별을 안 적음
  });

  testWidgets('여성을 고르면 아내와 함께 오는 줄도 남는다', (tester) async {
    await _open(tester);
    await tester.tap(_chip('여', 2));
    await tester.pumpAndSettle();

    expect(find.text('2건'), findsOneWidget); // Paulo 줄(Rita) + Ana 줄
    expect(find.text('2명'), findsWidgets); // 총은 여성 두 사람
  });
}
