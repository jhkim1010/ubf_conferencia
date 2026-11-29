import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/dashboard/screens/cancelled_screen.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/features/registration/widgets/cancel_sheet.dart';
import 'package:mana/features/registration/widgets/my_registration_card.dart';
import 'package:mana/l10n/app_localizations.dart';

// 참석 취소(082) 화면을 실제로 그려 본다. 서버 조회는 provider 를 덮어쓴다.
Widget wrap(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('취소 창: 몇 명만이면 취소를 막고, 이유를 골라 돌려준다', (tester) async {
    phone(tester);
    CancelChoice? got;
    var edited = false;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              got = await showCancelSheet(
                context,
                heads: 3,
                paidText: r'U$450',
                onEditInstead: () => edited = true,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('참석을 취소할까요?'), findsOneWidget);
    expect(find.text('함께 오는 분까지 모두 (3명)'), findsOneWidget);
    expect(find.textContaining(r'U$450'), findsOneWidget);

    // 몇 명만 — 확인 버튼이 꺼지고 고치러 가는 길이 나온다.
    await tester.tap(find.text('동반자 가운데 몇 명만'));
    await tester.pumpAndSettle();
    final confirm = find.widgetWithText(FilledButton, '3명 참석 취소');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    expect(find.text('등록 고치러 가기'), findsOneWidget);

    // 다시 모두로 — 이유를 고르고 적어서 취소.
    await tester.tap(find.text('함께 오는 분까지 모두 (3명)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('비자·여권'));
    await tester.enterText(find.byType(TextField), '  다음 해에 갑니다 ');
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(got?.code, 'visa');
    expect(got?.note, '다음 해에 갑니다');
    expect(edited, isFalse);
  });

  testWidgets('첫 화면 카드: 제출한 등록에는 취소가, 취소한 등록에는 환불과 다시 참석이', (tester) async {
    phone(tester);
    final rows = [
      {
        'registration_id': 'r1',
        'program_id': 'p1',
        'program_name': 'Conf 2027',
        'location': 'Buenos Aires',
        'start_date': '2027-01-02',
        'end_date': '2027-01-06',
        'currency': 'USD',
        'submitted': true,
        'heads': 3,
        'payment': {'status': 'pending', 'amount': '450.00'},
      },
      {
        'registration_id': 'r2',
        'program_id': 'p2',
        'program_name': 'Retreat 2026',
        'currency': 'USD',
        'submitted': true,
        'heads': 1,
        'cancelled_at': '2026-11-29T12:00:00Z',
        'cancel_reason_code': 'schedule',
        'payment': {'status': 'confirmed', 'amount': '180.00'},
        'refunded_at': '2026-11-30T12:00:00Z',
        'refunded_amount': '180.00',
      },
    ];
    await tester.pumpWidget(
      wrap(
        const SingleChildScrollView(child: MyRegistrationsSection()),
        overrides: [myRegistrationsProvider.overrideWith((_) async => rows)],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('내 수양회'), findsOneWidget);
    expect(find.text('등록 제출함'), findsOneWidget);
    expect(find.text('입금 확인 중'), findsOneWidget);
    expect(find.text('3명'), findsOneWidget);
    expect(find.text('참석 취소'), findsOneWidget);

    expect(find.textContaining('취소함 ·'), findsOneWidget);
    expect(find.text('이유: 일정이 겹침'), findsOneWidget);
    expect(find.textContaining('환불 받음'), findsOneWidget);
    expect(find.text('다시 참석하기'), findsOneWidget);
  });

  testWidgets('담당자: 돌려줄 돈 합계, 환불함 버튼, 누가 했는지 기록', (tester) async {
    phone(tester);
    final cancelled = [
      {
        'id': 'r1',
        'name': 'Pablo',
        'heads': 3,
        'cancelled_at': '2026-11-29T12:00:00Z',
        'cancelled_by_self': true,
        'cancel_reason_code': 'schedule',
        'cancel_reason': '3월에 갑니다',
        'payment': {'status': 'confirmed', 'amount': '450.00'},
      },
      {
        'id': 'r2',
        'name': 'Rosa',
        'heads': 1,
        'cancelled_at': '2026-11-18T12:00:00Z',
        'cancelled_by_self': false,
        'cancelled_by_name': 'Sara',
        'payment': {'status': 'confirmed', 'amount': '600.00'},
        'refunded_at': '2026-11-20T12:00:00Z',
        'refunded_amount': '600.00',
      },
    ];
    final log = [
      {
        'registration_id': 'r2',
        'action': 'refund',
        'amount': '600.00',
        'by_name': 'Sara',
        'by_role': 'co_admin',
        'name': 'Rosa',
        'created_at': '2026-11-20T12:00:00Z',
      },
      {
        'registration_id': 'r2',
        'action': 'cancel',
        'by_name': 'Sara',
        'by_role': 'co_admin',
        'reason_code': 'health',
        'name': 'Rosa',
        'created_at': '2026-11-18T12:00:00Z',
      },
    ];
    await tester.pumpWidget(
      wrap(
        const CancelledScreen(programId: 'p1'),
        overrides: [
          programCancelledProvider('p1').overrideWith((_) async => cancelled),
          programCancelLogProvider('p1').overrideWith((_) async => log),
          programByIdProvider(
            'p1',
          ).overrideWith((_) async => {'currency': 'USD'}),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('취소한 사람 · 2'), findsOneWidget);
    expect(find.text(r'U$ 450'), findsOneWidget); // 돌려줄 돈 — Rosa 는 끝남
    expect(find.text('1명 남음'), findsOneWidget);
    expect(find.text('4명'), findsOneWidget); // 비워진 자리
    expect(find.text('본인이 취소 · 일정이 겹침 · 3월에 갑니다'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, '환불함'), findsOneWidget);
    expect(find.text('환불 표시 거두기'), findsOneWidget);

    await tester.tap(find.text('기록 (2)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sara (공동 관리자)'), findsNWidgets(2));
    expect(find.text('건강'), findsOneWidget);
  });
}
