// 「변경을 요구합니다」(090) — 말씀 공부(언어·누구와), 숙소(누구와).
// "같이 있고 싶지 않다" 는 없다(2026-12-28 결정).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/retreat/providers/retreat_provider.dart';
import 'package:mana/features/retreat/widgets/change_request_section.dart';
import 'package:mana/l10n/app_localizations.dart';

Widget _wrap(List<dynamic> mine) => ProviderScope(
  overrides: [myChangeRequestsProvider.overrideWith((ref, id) async => mine)],
  child: MaterialApp(
    locale: const Locale('ko'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Scaffold(body: ChangeRequestSection(programId: 'p1')),
  ),
);

void main() {
  testWidgets('버튼을 누르면 말씀 공부 둘, 숙소 하나 — "같이 있고 싶지 않다" 는 없다', (tester) async {
    await tester.pumpWidget(_wrap(const []));
    await tester.pumpAndSettle();
    await tester.tap(find.text('변경을 요구합니다'));
    await tester.pumpAndSettle();
    expect(find.text('말씀 공부'), findsOneWidget);
    expect(find.text('숙소'), findsOneWidget);
    expect(find.text('언어를 바꾸고 싶습니다'), findsOneWidget);
    expect(find.text('누구와 같이 있고 싶습니다'), findsNWidgets(2));
    expect(find.textContaining('있고 싶지 않습니다'), findsNothing);
    expect(find.text('담당자에게만 갑니다. 이름을 적은 분에게는 알리지 않습니다.'), findsOneWidget);
  });

  testWidgets('언어를 고르지 않고 보내면 고르라고 한다', (tester) async {
    await tester.pumpWidget(_wrap(const []));
    await tester.pumpAndSettle();
    await tester.tap(find.text('변경을 요구합니다'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('언어를 바꾸고 싶습니다'));
    await tester.pumpAndSettle();
    expect(find.text('한국어'), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);
    await tester.tap(find.text('보내기'));
    await tester.pump();
    expect(find.text('언어를 하나 이상 고르세요'), findsOneWidget);
  });

  testWidgets('숙소의 "누구와" 는 이름이 없으면 보내지 않는다', (tester) async {
    await tester.pumpWidget(_wrap(const []));
    await tester.pumpAndSettle();
    await tester.tap(find.text('변경을 요구합니다'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('누구와 같이 있고 싶습니다').last);
    await tester.pumpAndSettle();
    expect(find.text('숙소 · 누구와 같이 있고 싶습니다'), findsOneWidget);
    await tester.tap(find.text('보내기'));
    await tester.pump();
    expect(find.text('이름을 적어 주세요'), findsOneWidget);
  });

  testWidgets('보낸 요구와 상태가 보이고, 확인 전인 것만 거둘 수 있다', (tester) async {
    await tester.pumpWidget(
      _wrap([
        {
          'id': 'a',
          'kind': 'language',
          'languages': ['ko'],
          'status': 'open',
        },
        {
          'id': 'b',
          'kind': 'with',
          'aboutRoom': true,
          'targetName': 'Luis',
          'status': 'done',
        },
        {
          'id': 'c',
          'kind': 'with',
          'aboutGroup': true,
          'targetName': 'Ana',
          'status': 'dismissed',
        },
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('보낸 요구'), findsOneWidget);
    expect(find.text('말씀 공부 언어 → 한국어'), findsOneWidget);
    expect(find.text('숙소: Luis 님과 같이'), findsOneWidget);
    expect(find.text('말씀 공부 조: Ana 님과 같이'), findsOneWidget);
    expect(find.text('담당자 확인 전'), findsOneWidget);
    expect(find.text('반영됨'), findsOneWidget);
    expect(find.text('반영하지 않음'), findsOneWidget);
    expect(find.text('거두기'), findsOneWidget);
  });
}
