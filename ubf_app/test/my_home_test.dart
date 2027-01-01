// 휴대폰 관리자 화면 맨 위 「나의 첫 화면 보기」(2027-01).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mana/features/home/screens/my_home_screen.dart';
import 'package:mana/features/home/widgets/my_home_button.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: MyHomeButton()),
      ),
      GoRoute(path: '/my-home', builder: (_, _) => const MyHomeScreen()),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // 등록한 수양회가 없는 관리자.
        myRegistrationsProvider.overrideWith((_) async => const []),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('ko'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('휴대폰에서는 단추가 보이고, 누르면 나의 첫 화면이 열린다', (tester) async {
    await _pump(tester, const Size(390, 844));
    expect(find.text('나의 첫 화면 보기'), findsOneWidget);
    expect(find.text('내 수양회 프로그램 · 분반 · 숙소'), findsOneWidget);

    await tester.tap(find.text('나의 첫 화면 보기'));
    await tester.pumpAndSettle();
    expect(find.text('나의 첫 화면'), findsOneWidget);
    // 등록이 없으면 빈 화면 대신 그렇다고 말한다.
    expect(find.text('아직 등록한 수양회가 없습니다.'), findsOneWidget);
  });

  testWidgets('컴퓨터·태블릿 관리자 화면에는 단추가 없다', (tester) async {
    await _pump(tester, const Size(1280, 800));
    expect(find.text('나의 첫 화면 보기'), findsNothing);
  });
}
