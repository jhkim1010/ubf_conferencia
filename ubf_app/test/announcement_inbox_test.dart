import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/assignment/providers/assignment_provider.dart';
import 'package:mana/features/home/widgets/announcement_inbox.dart';
import 'package:mana/l10n/app_localizations.dart';

// 홈의 공지함(083) — 푸시가 안 닿아도 자기 공지를 여기서 읽는다.

Map<String, dynamic> _a(String id, String body, {bool read = false}) => {
  'id': id,
  'program_name': 'Conferencia 2027',
  'title': null,
  'body': body,
  'body_i18n': {'ko': '$body(한)', 'es': body},
  'sent_at': '2027-01-20T12:00:00Z',
  'read_at': read ? '2027-01-20T13:00:00Z' : null,
};

Future<void> _open(WidgetTester tester, List<Map<String, dynamic>> rows) =>
    tester.pumpWidget(
      ProviderScope(
        overrides: [myAnnouncementsProvider.overrideWith((_) async => rows)],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AnnouncementInbox()),
        ),
      ),
    );

void main() {
  test('제 언어가 있으면 그것, 없으면 원문', () {
    final a = _a('1', 'Bus 9:00');
    expect(announcementText(a, 'body', 'ko'), 'Bus 9:00(한)');
    expect(announcementText(a, 'body', 'pt'), 'Bus 9:00');
    expect(announcementText(a, 'title', 'ko'), '');
  });

  testWidgets('받은 공지가 없으면 아무것도 안 보인다', (tester) async {
    await _open(tester, const []);
    await tester.pumpAndSettle();
    expect(find.text('공지'), findsNothing);
  });

  testWidgets('안 읽은 수와 최근 셋, 나머지는 모두 보기', (tester) async {
    await _open(tester, [
      _a('1', 'A'),
      _a('2', 'B'),
      _a('3', 'C', read: true),
      _a('4', 'D', read: true),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('공지'), findsOneWidget);
    expect(find.text('새 공지 2'), findsOneWidget);
    expect(find.text('모두 읽음'), findsOneWidget);
    expect(find.text('A(한)'), findsOneWidget);
    expect(find.text('C(한)'), findsOneWidget);
    expect(find.text('D(한)'), findsNothing);
    expect(find.text('모두 보기 (4)'), findsOneWidget);
  });
}
