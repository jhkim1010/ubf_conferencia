// 참가자 홈 — 내 방·내 조에서 함께하는 사람(2026-12).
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
  home: Scaffold(body: MyPeopleCard(mine: mine)),
);

void main() {
  testWidgets('방과 조, 같은 방 사람과 조원 이름이 보인다', (tester) async {
    await tester.pumpWidget(
      _wrap({
        'room': {
          'name': '302호',
          'floor': 3,
          'roommates': ['David Kim', 'Joy Kim'],
        },
        'group': {
          'name': '9조',
          'leader': 'Noé Jeong',
          'location': '세미나실 B',
          'members': ['André Kim', 'Joseph'],
        },
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('내 방 · 302호 · 3층'), findsOneWidget);
    expect(find.text('같은 방을 쓰는 분'), findsOneWidget);
    expect(find.text('David Kim'), findsOneWidget);
    expect(find.text('Joy Kim'), findsOneWidget);
    expect(find.text('내 조 · 9조'), findsOneWidget);
    expect(find.text('리더: Noé Jeong · 장소: 세미나실 B'), findsOneWidget);
    expect(find.text('조원'), findsOneWidget);
    expect(find.text('André Kim'), findsOneWidget);
    expect(find.text('Joseph'), findsOneWidget);
  });

  testWidgets('조만 있고 방은 아직이면 조만, 혼자면 그렇다고', (tester) async {
    await tester.pumpWidget(
      _wrap({
        'room': null,
        'group': {'name': '2조', 'members': <String>[]},
      }),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('내 방'), findsNothing);
    expect(find.text('내 조 · 2조'), findsOneWidget);
    expect(find.text('아직 같은 조에 배정된 분이 없습니다'), findsOneWidget);
  });

  testWidgets('방도 조도 없으면 아무것도 그리지 않는다', (tester) async {
    await tester.pumpWidget(_wrap({'room': null, 'group': null}));
    expect(find.byType(Card), findsNothing);
    await tester.pumpWidget(_wrap(null));
    expect(find.byType(Card), findsNothing);
  });
}
