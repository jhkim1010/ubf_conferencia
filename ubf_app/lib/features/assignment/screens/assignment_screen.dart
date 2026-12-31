import 'package:flutter/material.dart';
import '../../program/providers/program_provider.dart';
import '../../../core/constants/admin_scopes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/api_client.dart';
import '../../../core/utils/study_language.dart';
import '../assignment_search.dart';
import '../providers/assignment_provider.dart';
import 'service_assign_tab.dart';
import '../widgets/assignment_admin_actions.dart';
import '../widgets/split_board.dart';
import 'package:mana/l10n/app_localizations.dart';

// PRD F4 — 관리자 배정 화면 (숙소 · 말씀조)
class AssignmentScreen extends ConsumerWidget {
  final String programId;

  /// 처음 열 탭. 대시보드의 봉사 카드가 곧바로 봉사 탭으로 보낸다 —
  /// 숙소 탭을 지나 손으로 찾아가게 하면 카드를 누른 뜻이 없다.
  final int initialTab;

  const AssignmentScreen({
    super.key,
    required this.programId,
    this.initialTab = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // 안 맡은 분야는 탭 자체가 없다(059). 탭을 남겨 두면 눌러 들어갔다가
    // 403 을 만나고, 담당자는 앱이 고장 났다고 여긴다.
    final mine = scopesOf(
      ref.watch(programStatsProvider(programId)).valueOrNull?['myScopes'],
    );
    final tabs = <({IconData icon, String text, Widget body})>[
      if (canSee(mine, 'rooms'))
        (
          icon: Icons.meeting_room_outlined,
          text: l10n.setupTabRooms,
          body: _RoomsAssignTab(programId: programId),
        ),
      if (canSee(mine, 'groups'))
        (
          icon: Icons.groups_outlined,
          text: l10n.setupTabGroups,
          body: _GroupsAssignTab(programId: programId),
        ),
      if (canSee(mine, 'service'))
        (
          icon: Icons.volunteer_activism_outlined,
          text: l10n.asnTabService,
          body: ServiceAssignTab(programId: programId),
        ),
    ];
    if (tabs.isEmpty) {
      // 여기까지 올 길이 없어야 하지만, 깊은 링크로 들어올 수는 있다.
      return Scaffold(
        appBar: AppBar(title: Text(l10n.asnTitle)),
        body: _emptyHint(Icons.lock_outline, l10n.scopeNotYours),
      );
    }
    return DefaultTabController(
      length: tabs.length,
      initialIndex: initialTab.clamp(0, tabs.length - 1),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.asnTitle),
          // 조·숙소 담당만(2026-12): 변경 요구 목록(090), 참석자에게 공개(091).
          actions: [
            if (canSee(mine, 'groups') || canSee(mine, 'rooms')) ...[
              ChangeRequestsButton(programId: programId),
              PublishAssignmentsButton(programId: programId),
              const SizedBox(width: 8),
            ],
          ],
          bottom: TabBar(
            tabs: [for (final t in tabs) Tab(icon: Icon(t.icon), text: t.text)],
          ),
        ),
        body: TabBarView(children: [for (final t in tabs) t.body]),
      ),
    );
  }
}

Color _genderColor(String? g) => g == 'M'
    ? const Color(0xFF3B6FB0)
    : (g == 'F' ? const Color(0xFFB0547E) : Colors.grey);

/// 배정된 사람 한 명.
///
/// X 는 자리에서 빼는 것이고, 이름을 누르는 것은 [onTap] 이다 — 두 동작을
/// 한 곳에 두면 빼려다 방장을 세우게 된다. 그래서 지우기는 X 에만 둔다.
Widget _personChip(
  String name,
  String? gender,
  VoidCallback? onRemove, {
  bool isLeader = false,
  VoidCallback? onTap,
  // 이름 찾기에 걸린 사람. 방·조의 다른 사람 사이에서 바로 보여야 한다.
  bool hit = false,
}) {
  final chip = Chip(
    backgroundColor: hit ? const Color(0xFFFFE9A8) : null,
    side: hit ? const BorderSide(color: Color(0xFFC98A16), width: 1.5) : null,
    avatar: CircleAvatar(
      backgroundColor: _genderColor(gender),
      child: Text(
        name.isNotEmpty ? name.characters.first : '?',
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    ),
    label: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLeader) ...[
          const Icon(Icons.star, size: 12, color: Color(0xFFC98A16)),
          const SizedBox(width: 3),
        ],
        Text(
          name,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isLeader ? FontWeight.w700 : null,
          ),
        ),
      ],
    ),
    onDeleted: onRemove,
    deleteIcon: onRemove == null ? null : const Icon(Icons.close, size: 16),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
  if (onTap == null) return chip;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: chip,
  );
}

/// 이 사람을 옮길 때 **함께 가는 사람들**. 본인이 맨 앞이다.
///
/// 서로 지목하고 수락한 사람들이다(057). 자동 배정은 이들을 한 묶음으로
/// 다루는데 손으로 옮길 때만 한 명씩이면, 담당자가 한쪽만 옮긴 순간 짝이
/// 깨지고 아무도 그것을 알아채지 못한다.
List<String> _movesWith(Map<String, dynamic> person) => [
  person['registrationId'] as String,
  ...((person['withIds'] as List?) ?? const []).map((e) => '$e'),
];

/// 방에 함께 드는 동반자(069). 보호자 줄에 딸려 온다.
List<Map> _companionsOf(Map m) =>
    ((m['companions'] as List?) ?? const []).cast<Map>();

/// 방이 쓰는 침대 수 — 등록자 + 침대를 쓰는 동반자. 서버 정원 계산
/// (rooms/assign 의 occupied)과 같다. 예전에는 등록자만 세고 동반자 이름도
/// 그리지 않아, 둘을 보냈는데 한 명만 들어간 것처럼 보였다(2026-12).
int _occupiedBeds(List members) =>
    members.length +
    members.fold<int>(
      0,
      (n, m) =>
          n +
          _companionsOf(
            m as Map,
          ).where((c) => c['occupiesBed'] != false).length,
    );

// ═══════════════════════════════════════════════════════════
//  숙소 배정 탭
// ═══════════════════════════════════════════════════════════
class _RoomsAssignTab extends ConsumerWidget {
  final String programId;
  const _RoomsAssignTab({required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(roomAssignmentsProvider(programId));
    void refresh() => ref.invalidate(roomAssignmentsProvider(programId));

    Future<void> auto() async {
      try {
        final r = await ApiClient.autoAssignRooms(programId);
        refresh();
        if (context.mounted) {
          final unplaced = (r['unplaced'] as List?)?.length ?? 0;
          final msg = unplaced > 0
              ? '${l10n.asnAutoRoomsDone((r['assigned'] as num).toInt())} · ${l10n.asnUnplaced(unplaced)}'
              : l10n.asnAutoRoomsDone((r['assigned'] as num).toInt());
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
        }
      } on ApiException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red),
          );
        }
      }
    }

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.commonErrorDetail('$e'))),
      data: (data) {
        final rooms = (data['rooms'] as List).cast<Map<String, dynamic>>();
        final unassigned = (data['unassigned'] as List)
            .cast<Map<String, dynamic>>();
        if (rooms.isEmpty) {
          return _emptyHint(Icons.meeting_room_outlined, l10n.asnNoRooms);
        }
        // 이름 찾기(2026-12) — 그 사람이 든 방만 남기고, 방 사람은 모두.
        final searchKey = '$programId:rooms';
        final query = foldForSearch(
          ref.watch(assignmentSearchProvider(searchKey)),
        );
        final hitRooms = [
          for (final room in rooms)
            if (nameHits(_roomNames(room), query)) room,
        ];
        // 아무 방에도 없으면(아직 미배정인 사람) 방을 모두 둔다 — 그 사람을
        // 넣을 방을 골라야 하는데 방이 사라지면 할 수가 없다.
        final noHit = hitRooms.isEmpty;
        final shownRooms = noHit ? rooms : hitRooms;
        return SplitBoard(
          onRefresh: () async => refresh(),
          action: FilledButton.icon(
            onPressed: auto,
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.asnAutoAssign),
          ),
          left: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SearchField(
                hint: l10n.asnRoomSearch,
                onChanged: (v) =>
                    ref
                            .read(assignmentSearchProvider(searchKey).notifier)
                            .state =
                        v,
              ),
              const SizedBox(height: 8),
              _RoomDemandCard(
                demand: (data['demand'] as Map?)?.cast<String, dynamic>(),
                rooms: rooms,
              ),
              const SizedBox(height: 8),
              _UnassignedCard(
                people: unassigned,
                onTap: (p) => _pickRoom(context, ref, rooms, p, refresh),
              ),
            ],
          ),
          right: [
            if (noHit && query.isNotEmpty) _noHit(l10n),
            for (final room in shownRooms)
              _roomCard(context, ref, room, refresh, query: query),
          ],
          // 넓은 화면에서 방 카드를 두 칸으로 담는다. 한 줄에 방 하나씩이면
          // 방 수십 개를 보려고 한참 내려야 한다. 방 칩은 동반자 이름까지
          // 붙어 길어서 대개 한 줄에 하나씩 서므로 사람 수만큼 높이를 잡는다.
          rightWeights: [
            if (noHit && query.isNotEmpty) 1,
            for (final room in shownRooms)
              2 + ((room['members'] as List?)?.length ?? 0).toDouble(),
          ],
        );
      },
    );
  }

  Widget _roomCard(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> room,
    VoidCallback refresh, {
    String query = '',
  }) {
    final l10n = AppLocalizations.of(context)!;
    final members = (room['members'] as List).cast<Map<String, dynamic>>();
    final occupied = _occupiedBeds(members);
    final cap = (room['capacity'] as num).toInt();
    final extra = (room['extra_capacity'] as num?)?.toInt() ?? 0;
    final g = room['gender'] as String;
    final leaderId = room['leaderRegistrationId'] as String?;
    final leader = members.firstWhere(
      (m) => m['registrationId'] == leaderId,
      orElse: () => const {},
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.meeting_room,
                  size: 18,
                  color: _genderColor(g == 'mixed' ? null : g),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    // 이름 뒤 괄호는 최대 수용 인원(정원 + 여유 침상).
                    // 오른쪽 끝의 '사용/정원' 숫자는 넓은 화면에서 눈에서
                    // 멀어, 방을 고를 때 바로 보이는 자리에 한 번 더 적는다.
                    '${'${room['floor'] ?? ''} ${room['name']}'.trim()} (${cap + extra})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  extra > 0
                      ? l10n.asnRoomWithExtra(occupied, cap, extra)
                      : '$occupied/$cap',
                  style: TextStyle(
                    fontSize: 12,
                    // 여유까지 쓰고 있으면 그 사실이 눈에 띄어야 한다.
                    color: occupied > cap
                        ? Colors.orange[800]
                        : (occupied >= cap ? Colors.green : Colors.grey[600]),
                  ),
                ),
              ],
            ),
            // 방장. 현장에서 방에 무슨 일이 생기면 담당자가 먼저 찾는
            // 사람이다. 아직 없으면 그것도 말해 준다 — 빈 줄로 두면 세울 수
            // 있다는 것 자체를 모른다.
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.star,
                    size: 14,
                    color: leader.isEmpty
                        ? Colors.grey[400]
                        : const Color(0xFFC98A16),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    leader.isEmpty
                        ? l10n.asnNoRoomLeader
                        : l10n.asnRoomLeaderIs('${leader['name']}'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: leader.isEmpty ? Colors.grey[600] : null,
                    ),
                  ),
                ],
              ),
            ),
            if (members.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: members
                    .map(
                      (m) => _personChip(
                        [
                          m['name'] as String? ?? '',
                          for (final c in _companionsOf(m))
                            c['age'] == null
                                ? '${c['name']}'
                                : '${c['name']} (${c['age']})',
                        ].join(' + '),
                        m['gender'] as String?,
                        () async {
                          await ApiClient.unassignFromRoom(
                            programId,
                            m['registrationId'] as String,
                          );
                          refresh();
                        },
                        // 이름을 누르면 방장이 된다. 이미 방장이면 내린다.
                        isLeader: m['registrationId'] == leaderId,
                        hit:
                            query.isNotEmpty &&
                            nameHits([
                              '${m['name'] ?? ''}',
                              for (final c in _companionsOf(m)) '${c['name']}',
                            ], query),
                        // 다른 방을 쓰는 동반자(077)는 계정이 없어 방장이
                        // 될 수 없다.
                        onTap: m['isCompanion'] == true
                            ? null
                            : () => _setRoomLeader(
                                context,
                                room,
                                m,
                                isLeader: m['registrationId'] == leaderId,
                                refresh: refresh,
                              ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 방장을 세우거나 내린다. 이미 방장인 사람을 다시 누르면 내려간다 —
  /// 잘못 눌렀을 때 되돌릴 길이 그것뿐이다.
  Future<void> _setRoomLeader(
    BuildContext context,
    Map<String, dynamic> room,
    Map<String, dynamic> person, {
    required bool isLeader,
    required VoidCallback refresh,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await ApiClient.setRoomLeader(
        programId,
        room['id'] as String,
        isLeader ? null : person['registrationId'] as String,
      );
      refresh();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isLeader
                  ? l10n.asnNoRoomLeader
                  : l10n.asnRoomLeaderIs('${person['name']}'),
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _pickRoom(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> rooms,
    Map<String, dynamic> person,
    VoidCallback refresh,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final roomId = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(l10n.asnPickRoom),
        children: rooms.map((room) {
          final members = _occupiedBeds(room['members'] as List);
          final cap = (room['capacity'] as num).toInt();
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, room['id'] as String),
            child: Row(
              children: [
                Icon(
                  Icons.meeting_room,
                  size: 18,
                  color: _genderColor(
                    room['gender'] == 'mixed'
                        ? null
                        : room['gender'] as String?,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('${room['floor'] ?? ''} ${room['name']}'.trim()),
                ),
                Text(
                  '$members/$cap',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
    if (roomId == null) return;
    try {
      // 같이 있고 싶다고 서로 수락한 사람은 함께 옮긴다(057). 한 명만
      // 옮기면 자동 배정이 지켜 준 짝이 손으로 깨진다.
      for (final id in _movesWith(person)) {
        await ApiClient.assignToRoom(programId, roomId, id);
      }
      refresh();
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════
//  말씀조 배정 탭
// ═══════════════════════════════════════════════════════════
class _GroupsAssignTab extends ConsumerWidget {
  final String programId;
  const _GroupsAssignTab({required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(groupAssignmentsProvider(programId));
    void refresh() => ref.invalidate(groupAssignmentsProvider(programId));

    Future<void> auto() async {
      try {
        final r = await ApiClient.autoAssignGroups(programId);
        refresh();
        // 이미 조에 든 사람은 그대로 두고 새 사람만 넣는다(2026-12). 여러
        // 언어를 고른 분처럼 규칙으로 못 정한 사람은 남는다 — 명단에 표시된다.
        final unplaced = (r['unplaced'] as List?)?.length ?? 0;
        final done = l10n.asnAutoGroupsDone((r['assigned'] as num).toInt());
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                unplaced > 0 ? '$done · ${l10n.asnUnplaced(unplaced)}' : done,
              ),
            ),
          );
        }
      } on ApiException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red),
          );
        }
      }
    }

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.commonErrorDetail('$e'))),
      data: (data) {
        final groups = (data['groups'] as List).cast<Map<String, dynamic>>();
        final unassigned = (data['unassigned'] as List)
            .cast<Map<String, dynamic>>();
        if (groups.isEmpty) {
          return _emptyHint(Icons.groups_outlined, l10n.asnNoGroups);
        }
        // 왼쪽은 **참석자 전체**다(2026-12). 예전에는 미배정자만 있어,
        // 이미 조에 든 사람을 옮기려면 오른쪽 카드를 하나씩 뒤져야 했고
        // 누가 어느 조인지 한눈에 볼 길이 없었다.
        final seats =
            <_Seat>[
              for (final g in groups)
                for (final m
                    in (g['members'] as List).cast<Map<String, dynamic>>())
                  (person: m, group: g),
              for (final p in unassigned) (person: p, group: null),
            ]..sort(
              (a, b) => '${a.person['name']}'.toLowerCase().compareTo(
                '${b.person['name']}'.toLowerCase(),
              ),
            );
        // 왼쪽 명단의 찾기가 오른쪽 조 카드도 거른다(2026-12) — 그 사람이
        // 든 조만 남기고, 조원은 모두 보인다. 찾는 칸은 하나다.
        final searchKey = '$programId:groups';
        final query = foldForSearch(
          ref.watch(assignmentSearchProvider(searchKey)),
        );
        final hitGroups = [
          for (final g in groups)
            if (query.isEmpty ||
                (g['members'] as List).cast<Map<String, dynamic>>().any(
                  (m) => _seatHay((person: m, group: g)).contains(query),
                ))
              g,
        ];
        // 아무 조에도 없으면(미배정인 사람을 찾았을 때) 조를 모두 둔다 —
        // 그 사람을 끌어다 넣을 조가 보여야 한다.
        final noHit = hitGroups.isEmpty;
        final shownGroups = noHit ? groups : hitGroups;
        // 끌어 놓기는 좌우로 나뉜 넓은 화면에서만 — 폰에서는 명단과 조
        // 카드가 위아래로 쌓여 끌어 갈 곳이 화면 밖에 있다.
        final wide = MediaQuery.sizeOf(context).width >= SplitBoard.breakpoint;

        Future<void> move(Map<String, dynamic> person, String? groupId) =>
            _move(context, person, groups, groupId, refresh);

        return SplitBoard(
          onRefresh: () async => refresh(),
          leftWidth: 340,
          action: FilledButton.icon(
            onPressed: auto,
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.asnAutoAssign),
          ),
          left: _GroupRoster(
            seats: seats,
            draggable: wide,
            // 폰에서는 전체 명단이 조 카드를 한참 아래로 밀어낸다. 남은
            // 사람부터 보여 준다.
            startUnassigned: !wide && unassigned.isNotEmpty,
            onQuery: (v) =>
                ref.read(assignmentSearchProvider(searchKey).notifier).state =
                    v,
            onTap: (seat) async {
              final picked = await _pickGroup(
                context,
                groups,
                current: seat.group?['id'] as String?,
              );
              if (picked == null) return;
              await move(seat.person, picked.isEmpty ? null : picked);
            },
          ),
          right: [
            if (noHit && query.isNotEmpty) _noHit(l10n),
            for (final group in shownGroups)
              DragTarget<Map<String, dynamic>>(
                onAcceptWithDetails: (d) => move(d.data, group['id'] as String),
                builder: (context, candidates, _) => _groupCard(
                  context,
                  ref,
                  group,
                  refresh,
                  highlight: candidates.isNotEmpty,
                  query: query,
                ),
              ),
          ],
          rightWeights: [
            if (noHit && query.isNotEmpty) 1,
            for (final group in shownGroups)
              2 + ((group['members'] as List?)?.length ?? 0) / 2,
          ],
        );
      },
    );
  }

  Widget _groupCard(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> group,
    VoidCallback refresh, {
    bool highlight = false,
    String query = '',
  }) {
    final l10n = AppLocalizations.of(context)!;
    final members = (group['members'] as List).cast<Map<String, dynamic>>();
    final male = members.where((m) => m['gender'] == 'M').length;
    final female = members.where((m) => m['gender'] == 'F').length;
    final leader = group['leader_name'] as String?;
    // 조장은 조원 중에서 고른다(2026-12-31). 방장과 같이 이름을 누르면 된다.
    final leaderId = group['leaderRegistrationId'] as String?;
    final lang = studyLanguageLabel(group['studyLanguage'] as String?);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      // 이름을 끌어 이 카드 위에 올리면 놓을 자리임을 보여 준다.
      color: highlight ? const Color(0xFFFFF4DC) : null,
      shape: highlight
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFC98A16), width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.groups, size: 18, color: Color(0xFFC98A16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    group['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '${members.length} · ${l10n.genderMale}$male ${l10n.genderFemale}$female',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            // 조가 어느 언어로 모이는지(025)와 조장이 누구인지. 사람을 조에
            // 넣을 때 담당자가 맞춰 보는 것이 이 둘이다.
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  if (lang.isNotEmpty) ...[
                    const Icon(Icons.translate, size: 14),
                    const SizedBox(width: 5),
                    Text(lang, style: const TextStyle(fontSize: 11.5)),
                    const SizedBox(width: 12),
                  ],
                  Icon(
                    Icons.star,
                    size: 14,
                    color: (leader == null || leader.isEmpty)
                        ? Colors.grey[400]
                        : const Color(0xFFC98A16),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      (leader == null || leader.isEmpty)
                          // 빈 줄로 두면 이름을 눌러 정할 수 있다는 것을 모른다.
                          ? (members.isEmpty
                                ? l10n.asnNoGroupLeader
                                : l10n.asnGroupLeaderTapHint)
                          : l10n.asnGroupLeaderIs(leader),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: (leader == null || leader.isEmpty)
                            ? Colors.grey[600]
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (members.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: members
                    .map(
                      (m) => _personChip(
                        m['name'] as String? ?? '',
                        m['gender'] as String?,
                        hit:
                            query.isNotEmpty &&
                            _seatHay((person: m, group: group)).contains(query),
                        () async {
                          await ApiClient.unassignFromGroup(
                            programId,
                            m['registrationId'] as String,
                          );
                          refresh();
                        },
                        // 이름을 누르면 조장이 된다. 이미 조장이면 내린다.
                        isLeader: m['registrationId'] == leaderId,
                        // 동반자(078)는 계정이 없어 조장이 될 수 없다.
                        onTap: m['isCompanion'] == true
                            ? null
                            : () => _setGroupLeader(
                                context,
                                group,
                                m,
                                isLeader: m['registrationId'] == leaderId,
                                refresh: refresh,
                              ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 조장을 세우거나 내린다. 이미 조장인 사람을 다시 누르면 내려간다.
  Future<void> _setGroupLeader(
    BuildContext context,
    Map<String, dynamic> group,
    Map<String, dynamic> person, {
    required bool isLeader,
    required VoidCallback refresh,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await ApiClient.setGroupLeader(
        programId,
        group['id'] as String,
        isLeader ? null : person['registrationId'] as String,
      );
      refresh();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isLeader
                  ? l10n.asnNoGroupLeader
                  : l10n.asnGroupLeaderIs('${person['name']}'),
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
  }

  /// 조를 고른다. 이미 조가 있는 사람이면 그 조에 표시를 하고, 맨 아래에
  /// "조에서 빼기" 를 둔다. 돌려주는 값: 조 id, 빼기는 빈 문자열, 닫으면 null.
  Future<String?> _pickGroup(
    BuildContext context,
    List<Map<String, dynamic>> groups, {
    String? current,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.asnPickGroup),
        children: [
          for (final group in groups)
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(dialogContext, group['id'] as String),
              child: Row(
                children: [
                  Icon(
                    group['id'] == current ? Icons.check_circle : Icons.groups,
                    size: 18,
                    color: const Color(0xFFC98A16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      [
                        group['name'] as String,
                        studyLanguageLabel(group['studyLanguage'] as String?),
                      ].where((t) => t.isNotEmpty).join(' · '),
                      style: TextStyle(
                        fontWeight: group['id'] == current
                            ? FontWeight.w700
                            : null,
                      ),
                    ),
                  ),
                  Text(
                    '${(group['members'] as List).length}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          if (current != null) ...[
            const Divider(),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, ''),
              child: Row(
                children: [
                  Icon(
                    Icons.remove_circle_outline,
                    size: 18,
                    color: Colors.red[400],
                  ),
                  const SizedBox(width: 10),
                  Text(l10n.asnRemoveFromGroup),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 사람을 조에 넣거나([groupId] 가 null 이면) 뺀다.
  ///
  /// 넣을 때는 함께 가는 사람도 같이 옮긴다(057) — 한 명만 옮기면 자동
  /// 배정이 지켜 준 짝이 손으로 깨진다. 이미 조에 든 사람은 짝 정보가 없어
  /// 그 사람만 옮겨진다.
  Future<void> _move(
    BuildContext context,
    Map<String, dynamic> person,
    List<Map<String, dynamic>> groups,
    String? groupId,
    VoidCallback refresh,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final id = person['registrationId'] as String;
    try {
      if (groupId == null) {
        await ApiClient.unassignFromGroup(programId, id);
      } else {
        for (final m in _movesWith(person)) {
          await ApiClient.assignToGroup(programId, groupId, m);
        }
      }
      refresh();
      if (groupId != null && context.mounted) {
        final group = groups.firstWhere(
          (g) => g['id'] == groupId,
          orElse: () => const {},
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(
              l10n.asnMovedTo('${person['name']}', '${group['name'] ?? ''}'),
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.red),
        );
      }
    }
  }
}

// ── 말씀조 참석자 명단 ────────────────────────────────────────
/// 명단의 한 줄 — 사람과, 그 사람이 든 조(없으면 null).
typedef _Seat = ({Map<String, dynamic> person, Map<String, dynamic>? group});

/// 명단 한 줄의 둘째 줄 — 언어·지부·나라.
String _seatSub(Map<String, dynamic> p) => [
  studyLanguagesLabel(p['studyLanguages']),
  '${p['branch'] ?? ''}'.trim(),
  '${p['country'] ?? ''}'.trim(),
].where((t) => t.isNotEmpty).join(' · ');

/// 찾기가 보는 글 — 이름·언어·지부·나라·조 이름. 왼쪽 명단과 오른쪽 조
/// 카드가 같은 것으로 걸러야 둘이 어긋나지 않는다.
String _seatHay(_Seat s) => foldForSearch(
  [
    '${s.person['name']}',
    _seatSub(s.person),
    '${s.group?['name'] ?? ''}',
  ].join(' '),
);

/// 방에서 찾을 이름 — 등록자와 그에 딸린 동반자.
List<String> _roomNames(Map<String, dynamic> room) => [
  for (final m in (room['members'] as List).cast<Map>()) ...[
    '${m['name'] ?? ''}',
    for (final c in _companionsOf(m)) '${c['name'] ?? ''}',
  ],
];

/// 찾는 이름이 든 곳이 없을 때 — 모두 보여 준다고 알린다.
Widget _noHit(AppLocalizations l10n) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: Text(
    l10n.asnSearchNoHit,
    textAlign: TextAlign.center,
    style: TextStyle(color: Colors.grey[700]),
  ),
);

/// 숙소 탭 왼쪽 위의 찾기 칸. 말씀조 탭 명단의 것과 같은 모양.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    decoration: InputDecoration(
      isDense: true,
      prefixIcon: const Icon(Icons.search, size: 18),
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12),
      border: const OutlineInputBorder(),
    ),
    style: const TextStyle(fontSize: 13),
    onChanged: onChanged,
  );
}

enum _RosterFilter { all, unassigned, assigned }

/// 말씀조 탭 왼쪽의 참석자 전체 명단(2026-12).
///
/// 조를 짜는 사람이 맞춰 보는 것은 언어·지부·나라·성별이다. 그래서 한 줄에
/// 그것을 모두 적고, 오른쪽 끝에 지금 든 조를 적는다. 찾기는 이 전부를 본다 —
/// "멘도사" 를 치면 그 지부 사람이, "한국어" 를 치면 한국어로 공부할 사람이
/// 나온다.
class _GroupRoster extends StatefulWidget {
  final List<_Seat> seats;
  final void Function(_Seat) onTap;

  /// 이름을 조 카드로 끌어다 놓을 수 있는가. 넓은 화면에서만.
  final bool draggable;

  /// 미배정 거르기로 시작할지.
  final bool startUnassigned;

  /// 찾는 말이 바뀔 때 — 오른쪽 조 카드도 그것으로 거른다.
  final ValueChanged<String>? onQuery;

  const _GroupRoster({
    required this.seats,
    required this.onTap,
    required this.draggable,
    required this.startUnassigned,
    this.onQuery,
  });

  @override
  State<_GroupRoster> createState() => _GroupRosterState();
}

class _GroupRosterState extends State<_GroupRoster> {
  late _RosterFilter _filter = widget.startUnassigned
      ? _RosterFilter.unassigned
      : _RosterFilter.all;
  String _query = '';

  static String _sub(Map<String, dynamic> p) => _seatSub(p);

  bool _matches(_Seat s) => _query.isEmpty || _seatHay(s).contains(_query);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = widget.seats;
    final unassigned = all.where((s) => s.group == null).length;
    final shown = all.where((s) {
      final keep = switch (_filter) {
        _RosterFilter.all => true,
        _RosterFilter.unassigned => s.group == null,
        _RosterFilter.assigned => s.group != null,
      };
      return keep && _matches(s);
    }).toList();

    Widget filterChip(_RosterFilter f, String label) => ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: _filter == f,
      onSelected: (_) => setState(() => _filter = f),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.asnRosterTitle(all.length),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search, size: 18),
            hintText: l10n.asnRosterSearch,
            hintStyle: const TextStyle(fontSize: 12),
            border: const OutlineInputBorder(),
          ),
          style: const TextStyle(fontSize: 13),
          onChanged: (v) {
            setState(() => _query = foldForSearch(v));
            widget.onQuery?.call(v);
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            filterChip(_RosterFilter.all, '${l10n.asnFilterAll} ${all.length}'),
            filterChip(
              _RosterFilter.unassigned,
              '${l10n.asnUnassigned} $unassigned',
            ),
            filterChip(
              _RosterFilter.assigned,
              '${l10n.asnFilterAssigned} ${all.length - unassigned}',
            ),
          ],
        ),
        if (widget.draggable) ...[
          const SizedBox(height: 6),
          Text(
            l10n.asnRosterDragHint,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
        const SizedBox(height: 6),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              _filter == _RosterFilter.unassigned && _query.isEmpty
                  ? l10n.asnAllAssigned
                  : l10n.asnRosterNoMatch,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          )
        else
          for (final s in shown) _row(context, s),
      ],
    );
  }

  Widget _row(BuildContext context, _Seat seat) {
    final l10n = AppLocalizations.of(context)!;
    final p = seat.person;
    final name = '${p['name'] ?? ''}';
    final age = p['age'];
    final sub = _sub(p);
    final paired = ((p['withIds'] as List?) ?? const []).isNotEmpty;
    final group = seat.group;
    // 여러 언어를 고른 분은 자동 배정이 넣지 않는다(2026-12 결정) —
    // 담당자가 직접 정하도록 표시한다.
    final multiLang =
        group == null && ((p['studyLanguages'] as List?)?.length ?? 0) > 1;

    final row = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => widget.onTap(seat),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
          child: Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: _genderColor(p['gender'] as String?),
                child: Text(
                  name.isNotEmpty ? name.characters.first : '?',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            age == null ? name : '$name ($age)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        // 함께 옮겨 가는 짝이 있다(057).
                        if (paired) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.link,
                            size: 14,
                            color: Colors.indigo.shade300,
                          ),
                        ],
                      ],
                    ),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    if (multiLang)
                      Text(
                        l10n.asnMultiLangPick,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepOrange[700],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                constraints: const BoxConstraints(maxWidth: 96),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: group == null
                      ? Colors.amber[100]
                      : const Color(0xFFC98A16).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  group == null ? l10n.asnUnassigned : '${group['name']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: group == null ? Colors.amber[900] : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!widget.draggable) return row;
    return Draggable<Map<String, dynamic>>(
      data: p,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(name, style: const TextStyle(fontSize: 13)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: row),
      child: row,
    );
  }
}

// ── 방 수요 카드 ──────────────────────────────────────────────
/// 부부실이 필요한 사람·일반실에 드는 사람(서버 room_demand.js)과, 만들어 둔
/// 부부실·가족실 수. 방을 몇 개 더 만들지 담당자가 여기서 정한다.
/// 부부·가족실 자리가 모자라면 그것도 말해 준다 — 모자란 채로 자동 배정을
/// 돌리면 남는 쌍은 배정되지 않고 남는다.
class _RoomDemandCard extends StatelessWidget {
  final Map<String, dynamic>? demand;
  final List<Map<String, dynamic>> rooms;
  const _RoomDemandCard({required this.demand, required this.rooms});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int n(String k) => (demand?[k] as num?)?.toInt() ?? 0;
    int count(String type) => rooms.where((r) => r['room_type'] == type).length;
    int beds(String type) => rooms
        .where((r) => r['room_type'] == type)
        .fold(0, (s, r) => s + ((r['capacity'] as num?)?.toInt() ?? 0));
    final couplePeople = n('couplePeople');
    final short = couplePeople - beds('couple') - beds('family');
    const style = TextStyle(fontSize: 12);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (demand != null) ...[
            Text(
              l10n.asnDemandCouple(couplePeople, n('coupleUnits')),
              style: style.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(l10n.asnDemandDorm(n('dormPeople')), style: style),
            const Divider(height: 14),
          ],
          Text(
            l10n.asnCoupleRoomCount(count('couple'), beds('couple')),
            style: style,
          ),
          if (count('family') > 0)
            Text(
              l10n.asnFamilyRoomCount(count('family'), beds('family')),
              style: style,
            ),
          if (demand != null && short > 0) ...[
            const SizedBox(height: 4),
            Text(
              l10n.asnMixedShort(short),
              style: style.copyWith(
                color: Colors.red[700],
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── 미배정 카드 ───────────────────────────────────────────────
class _UnassignedCard extends StatelessWidget {
  final List<Map<String, dynamic>> people;
  final void Function(Map<String, dynamic>) onTap;

  const _UnassignedCard({required this.people, required this.onTap});

  /// 함께 옮겨 가는 사람들을 **한 줄**로 묶는다 — "누구 + 누구".
  ///
  /// 서로 지목한 짝(057), 따로 등록했지만 같은 방을 원하는 가족이 한 묶음이다.
  /// 예전에는 사람마다 칩이 하나씩이고 "+1" 만 붙어, 누구와 묶였는지 알려면
  /// 눌러 봐야 했다. 누르면 묶음 전체가 함께 옮겨 간다(_movesWith).
  List<List<Map<String, dynamic>>> _lines() {
    final byId = {for (final p in people) '${p['registrationId']}': p};
    final shown = <String>{};
    final lines = <List<Map<String, dynamic>>>[];
    for (final p in people) {
      final id = '${p['registrationId']}';
      if (shown.contains(id)) continue;
      final line = [
        for (final m in _movesWith(p))
          if (byId[m] != null && !shown.contains(m)) byId[m]!,
      ];
      shown.addAll(line.map((m) => '${m['registrationId']}'));
      lines.add(line.isEmpty ? [p] : line);
    }
    return lines;
  }

  bool _hasCompanions(Map<String, dynamic> p) =>
      ((p['companions'] as List?) ?? const []).isNotEmpty;

  /// 한 사람과, 그 사람과 한 방에 드는 함께 등록한 동반자(069).
  /// 동반자에게는 나이를 붙인다 — 아기인지 아이인지에 따라 침대가 다르다.
  String _label(Map<String, dynamic> p) {
    final name = '${p['name']}';
    final cs = ((p['companions'] as List?) ?? const []).map((c) {
      final m = c as Map;
      return m['age'] == null ? '${m['name']}' : '${m['name']} (${m['age']})';
    });
    return [name, ...cs].join(' + ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (people.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, size: 18, color: Colors.green[600]),
            const SizedBox(width: 8),
            Text(
              l10n.asnAllAssigned,
              style: TextStyle(color: Colors.green[800]),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.asnUnassignedCount(people.length),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.amber[900],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final line in _lines())
                ActionChip(
                  avatar: CircleAvatar(
                    backgroundColor: _genderColor(
                      line.first['gender'] as String?,
                    ),
                    child: Text(
                      '${line.first['name']}'.isNotEmpty
                          ? '${line.first['name']}'.characters.first
                          : '?',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                  label: Text(
                    line.map(_label).join(' + '),
                    style: const TextStyle(fontSize: 12),
                  ),
                  // 둘 이상이 함께 가는 줄은 테두리로 구별한다.
                  side: line.length > 1 || _hasCompanions(line.first)
                      ? BorderSide(color: Colors.indigo.shade300, width: 1.4)
                      : null,
                  onPressed: () => onTap(line.first),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _emptyHint(IconData icon, String message) => Center(
  child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48, color: Colors.grey[400]),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[600]),
        ),
      ],
    ),
  ),
);
