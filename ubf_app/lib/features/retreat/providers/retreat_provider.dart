import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/api_client.dart';

/// 내 방·조·확정된 봉사·비행 — 수양회 준비·진행 화면용.
final myAssignmentProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (_, programId) => ApiClient.getMyAssignment(programId),
    );

/// 수양회 일정 — 진행 중 홈의 "다음 순서"와 오늘 일정.
final retreatSchedulesProvider = FutureProvider.autoDispose
    .family<List<dynamic>, String>(
      (_, programId) => ApiClient.getSchedules(programId),
    );

/// 내가 남긴 조·숙소 변경 요구(090).
final myChangeRequestsProvider = FutureProvider.autoDispose
    .family<List<dynamic>, String>(
      (_, programId) => ApiClient.getMyChangeRequests(programId),
    );
