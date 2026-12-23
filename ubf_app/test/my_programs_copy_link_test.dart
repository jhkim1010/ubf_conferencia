import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/features/program/screens/my_programs_screen.dart';
import 'package:mana/l10n/app_localizations.dart';

// 내 수양회 목록의 "링크 복사"(2026-12). 초대 링크가 수양회를 만든 직후
// 화면에만 있어, 그 뒤로는 다시 얻을 길이 없었다.

const _id = '6f0c1d2e-3a4b-4c5d-8e9f-0a1b2c3d4e5f';

void main() {
  testWidgets('수정 옆의 링크 복사가 초대 링크를 클립보드에 넣는다', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          leaderProgramsProvider.overrideWith(
            (_) async => [
              {
                'id': _id,
                'name': 'Conferencia 2027',
                'start_date': '2027-01-21',
                'end_date': '2027-01-24',
                'registration_count': 3,
                'currency': 'USD',
              },
            ],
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
          home: MyProgramsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('링크 복사'));
    await tester.pumpAndSettle();

    expect(copied, 'https://ubf.coolsistema.com/?program=$_id');
    expect(find.text('초대 링크를 복사했습니다'), findsOneWidget);
  });
}
