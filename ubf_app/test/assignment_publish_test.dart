// 조·숙소 공개(091)와 담당자 변경 요구 목록(090), 2026-12.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/assignment/providers/assignment_provider.dart';
import 'package:mana/features/assignment/widgets/assignment_admin_actions.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/features/retreat/providers/retreat_provider.dart';
import 'package:mana/features/retreat/widgets/retreat_now_section.dart';
import 'package:mana/l10n/app_localizations.dart';

Widget _app(Widget body, List<Override> overrides) => ProviderScope(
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
    home: Scaffold(body: SingleChildScrollView(child: body)),
  ),
);

String _day(int fromToday) {
  final d = DateTime.now().add(Duration(days: fromToday));
  return '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
}

const _mine = {
  'published': true,
  'room': {
    'name': '101',
    'floor': '1',
    'roommates': ['Luis'],
  },
  'group': {
    'name': '3조',
    'members': ['Ana'],
  },
  'services': [],
};

List<Override> _home({required bool published, required Map mine}) => [
  myRegistrationsProvider.overrideWith(
    (ref) async => [
      {
        'program_id': 'p1',
        'program_name': '수양회',
        // 한 달 뒤 — 이틀 전 창 밖이다.
        'start_date': _day(30),
        'end_date': _day(33),
        'submitted': true,
        'cancelled_at': null,
        'assignments_published': published,
      },
    ],
  ),
  myAssignmentProvider.overrideWith(
    (ref, id) async => Map<String, dynamic>.from(mine),
  ),
  myChangeRequestsProvider.overrideWith((ref, id) async => const []),
];

void main() {
  testWidgets('공개 뒤에는 이틀 전이 아니어도 조·숙소와 변경 요구 단추가 보인다', (tester) async {
    await tester.pumpWidget(
      _app(const RetreatNowSection(), _home(published: true, mine: _mine)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('3조'), findsWidgets);
    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('변경을 요구합니다'), findsOneWidget);
  });

  testWidgets('공개 전에는 아무것도 보이지 않는다', (tester) async {
    await tester.pumpWidget(
      _app(
        const RetreatNowSection(),
        _home(published: false, mine: {..._mine, 'published': false}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('3조'), findsNothing);
    expect(find.text('변경을 요구합니다'), findsNothing);
  });

  testWidgets('공개 단추: 공개 전이면 「공개」, 뒤면 「공개됨」', (tester) async {
    await tester.pumpWidget(
      _app(const PublishAssignmentsButton(programId: 'p1'), [
        assignmentsPublishProvider.overrideWith(
          (ref, id) async => {'publishedAt': null},
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('공개'), findsOneWidget);
    await tester.tap(find.text('공개'));
    await tester.pumpAndSettle();
    expect(find.text('조와 숙소를 참석자에게 공개할까요?'), findsOneWidget);

    await tester.pumpWidget(
      _app(const PublishAssignmentsButton(programId: 'p2'), [
        assignmentsPublishProvider.overrideWith(
          (ref, id) async => {'publishedAt': '2026-12-28T00:00:00Z'},
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('공개됨'), findsOneWidget);
  });

  testWidgets('담당자 요구 목록: 누가·무엇을·메모·상태', (tester) async {
    await tester.pumpWidget(
      _app(const ChangeRequestsButton(programId: 'p1'), [
        programChangeRequestsProvider.overrideWith(
          (ref, id) async => [
            {
              'id': 'a',
              'requester': 'Pedro',
              'kind': 'with',
              'aboutRoom': true,
              'targetName': 'Luis',
              'note': '친구입니다',
              'status': 'open',
            },
            {
              'id': 'b',
              'requester': 'Sara',
              'kind': 'language',
              'languages': ['en'],
              'status': 'done',
            },
          ],
        ),
      ]),
    );
    await tester.pumpAndSettle();
    // 확인 전 1건이 배지로.
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_note));
    await tester.pumpAndSettle();
    expect(find.text('Pedro'), findsOneWidget);
    expect(find.textContaining('숙소: Luis 님과 같이'), findsOneWidget);
    expect(find.textContaining('친구입니다'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('반영됨'), findsOneWidget);
    expect(find.text('담당자 확인 전'), findsOneWidget);
  });
}
