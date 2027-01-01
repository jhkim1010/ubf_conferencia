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
  retreatSchedulesProvider.overrideWith(
    (ref, id) async => [
      {'title': '개회 예배', 'scheduled_at': '${_day(30)}T20:30:00'},
      {'title': '도착 · 등록', 'scheduled_at': '${_day(30)}T14:00:00'},
      {'title': '주제 강의', 'scheduled_at': '${_day(31)}T09:30:00'},
    ],
  ),
];

Future<void> _twice(WidgetTester tester, Finder f) async {
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 60));
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('공개 뒤에는 이틀 전이 아니어도 조·숙소와 변경 요구 단추가 보인다', (tester) async {
    await tester.pumpWidget(
      _app(const RetreatNowSection(), _home(published: true, mine: _mine)),
    );
    await tester.pumpAndSettle();
    // 방 번호(층)·조 번호만 단추로. 이름은 접혀 있다.
    expect(find.text('101 (1층)'), findsOneWidget);
    expect(find.text('3조'), findsOneWidget);
    expect(find.text('Luis'), findsNothing);
    expect(find.text('변경을 요구합니다'), findsOneWidget);
    // 단추를 두 번 누르면 같이 쓰는 사람이 펼쳐지고, 다시 두 번이면 접힌다.
    await _twice(tester, find.text('101 (1층)'));
    expect(find.text('Luis'), findsOneWidget);
    await _twice(tester, find.text('101 (1층)'));
    expect(find.text('Luis'), findsNothing);
  });

  testWidgets('한 달 전에도 이름·날짜와 날짜별 프로그램이 보인다', (tester) async {
    await tester.pumpWidget(
      _app(const RetreatNowSection(), _home(published: true, mine: _mine)),
    );
    await tester.pumpAndSettle();
    expect(find.text('수양회'), findsOneWidget);
    expect(find.text('D-30'), findsOneWidget);
    expect(find.text('수양회 프로그램'), findsOneWidget);
    // 첫날이 먼저 골라져 있고, 그날 순서는 시각순.
    final first = tester.getTopLeft(find.text('도착 · 등록')).dy;
    final second = tester.getTopLeft(find.text('개회 예배')).dy;
    expect(first, lessThan(second));
    expect(find.text('주제 강의'), findsNothing);
  });

  testWidgets('공개 전에는 방·조가 보이지 않는다', (tester) async {
    await tester.pumpWidget(
      _app(
        const RetreatNowSection(),
        _home(published: false, mine: {..._mine, 'published': false}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('3조'), findsNothing);
    expect(find.text('변경을 요구합니다'), findsNothing);
    // 프로그램은 공개 전에도 보이고, 방·조 자리에는 공개되면 나온다고 적는다.
    expect(find.text('수양회 프로그램'), findsOneWidget);
    expect(find.text('숙소와 분반은 담당자가 공개하면 여기에 나옵니다'), findsOneWidget);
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
