// 「내 수양회」 카드의 날짜 — DATE 칸은 시간대를 바꾸지 않는다(2026-12-30).
//
// 서쪽 시간대에서만 드러나는 잘못이라, 이 시험은 TZ 를 바꿔 돌려 봐야 뜻이
// 있다: TZ=America/Argentina/Buenos_Aires flutter test test/my_registration_card_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/registration/widgets/my_registration_card.dart';
import 'package:mana/l10n/app_localizations.dart';

void main() {
  testWidgets('수양회 날짜는 서버의 날짜 그대로 — 하루 당겨지지 않는다', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('ko'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: MyRegistrationCard(
                row: {
                  'program_id': 'p1',
                  'program_name': '수양회',
                  'location': 'Pilar',
                  'start_date': '2027-01-21T00:00:00.000Z',
                  'end_date': '2027-01-24T00:00:00.000Z',
                  'submitted': true,
                  'cancelled_at': null,
                  'payment': {'status': null, 'amount': null},
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Pilar · 1월 21일–1월 24일'), findsOneWidget);
  });
}
