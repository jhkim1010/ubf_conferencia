import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/assignment/providers/assignment_provider.dart';
import 'package:mana/features/assignment/screens/assignment_screen.dart';
import 'package:mana/features/program/providers/program_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

// 숙소 배정 화면 위의 부부실 요청·일반실 인원과 부부실 수(2026-12).

Map<String, dynamic> _room(String id, String type, int cap) => {
  'id': id,
  'name': id,
  'floor': null,
  'room_type': type,
  'capacity': cap,
  'extra_capacity': 0,
  'gender': type == 'dorm' ? 'M' : 'mixed',
  'leaderRegistrationId': null,
  'members': <Map<String, dynamic>>[],
};

Future<void> _pump(WidgetTester tester, Map<String, dynamic> data) async {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        programStatsProvider('p').overrideWith((_) async => null),
        roomAssignmentsProvider('p').overrideWith((_) async => data),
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
        home: AssignmentScreen(programId: 'p'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('부부실 요청·일반실 인원과 부부실·가족실 수를 보인다', (tester) async {
    await _pump(tester, {
      'rooms': [
        _room('c1', 'couple', 2),
        _room('c2', 'couple', 2),
        _room('f1', 'family', 4),
        _room('d1', 'dorm', 10),
      ],
      'demand': {'coupleUnits': 3, 'couplePeople': 7, 'dormPeople': 40},
      'unassigned': <Map<String, dynamic>>[],
    });
    expect(find.text('부부실 요청 7명 (3가정)'), findsOneWidget);
    expect(find.text('일반실 40명'), findsOneWidget);
    expect(find.text('부부실 2개 (4석)'), findsOneWidget);
    expect(find.text('가족실 1개 (4석)'), findsOneWidget);
    // 7명에 8석 — 모자라지 않다.
    expect(find.textContaining('부족'), findsNothing);
  });

  testWidgets('부부·가족실 자리가 모자라면 알린다', (tester) async {
    await _pump(tester, {
      'rooms': [_room('c1', 'couple', 2), _room('d1', 'dorm', 10)],
      'demand': {'coupleUnits': 2, 'couplePeople': 5, 'dormPeople': 3},
      'unassigned': <Map<String, dynamic>>[],
    });
    expect(find.text('부부·가족실 자리 3석 부족'), findsOneWidget);
    expect(find.textContaining('가족실 0개'), findsNothing);
  });
}
