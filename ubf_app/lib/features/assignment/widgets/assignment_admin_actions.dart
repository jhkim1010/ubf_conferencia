import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/api_client.dart';
import '../../../core/utils/study_language.dart';
import '../providers/assignment_provider.dart';

// 배정 화면 위쪽의 두 단추(2026-12):
//   「공개」(091)       — 누르기 전에는 참석자 홈에 조·숙소가 안 보인다.
//   「변경 요구」(090)  — 참석자가 남긴 부탁. 조 요구는 조 담당, 숙소 요구는
//                        숙소 담당에게만 온다(서버가 분야로 거른다).

/// 조·숙소 공개 단추. 공개 전이면 「공개」, 공개 뒤면 「공개됨」(누르면 거두기).
class PublishAssignmentsButton extends ConsumerWidget {
  const PublishAssignmentsButton({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(assignmentsPublishProvider(programId)).valueOrNull;
    if (state == null) return const SizedBox.shrink();
    final published = state['publishedAt'] != null;

    Future<void> toggle() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            published ? l10n.asnUnpublishTitle : l10n.asnPublishTitle,
          ),
          content: Text(
            published ? l10n.asnUnpublishBody : l10n.asnPublishBody,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(published ? l10n.asnUnpublish : l10n.asnPublish),
            ),
          ],
        ),
      );
      if (ok != true) return;
      try {
        await ApiClient.setAssignmentsPublished(programId, !published);
        ref.invalidate(assignmentsPublishProvider(programId));
      } on ApiException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red),
          );
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: published
          ? OutlinedButton.icon(
              onPressed: toggle,
              icon: const Icon(Icons.visibility, size: 18),
              label: Text(l10n.asnPublished),
            )
          : FilledButton.tonalIcon(
              onPressed: toggle,
              icon: const Icon(Icons.visibility_off_outlined, size: 18),
              label: Text(l10n.asnPublish),
            ),
    );
  }
}

/// 변경 요구 단추 — 확인 전인 요구 수를 붙인다. 누르면 목록.
class ChangeRequestsButton extends ConsumerWidget {
  const ChangeRequestsButton({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final rows =
        ref.watch(programChangeRequestsProvider(programId)).valueOrNull ??
        const [];
    final open = rows.whereType<Map>().where((r) => r['status'] == 'open');
    return IconButton(
      tooltip: l10n.asnRequestsTitle,
      icon: Badge(
        isLabelVisible: open.isNotEmpty,
        label: Text('${open.length}'),
        child: const Icon(Icons.edit_note),
      ),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => ChangeRequestsSheet(programId: programId),
      ),
    );
  }
}

/// 요구 목록. 확인 전인 것이 위. 담당자가 반영함·반영 안 함을 표시한다.
class ChangeRequestsSheet extends ConsumerWidget {
  const ChangeRequestsSheet({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(programChangeRequestsProvider(programId));
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                l10n.asnRequestsTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.asnRequestsHint,
                style: const TextStyle(fontSize: 12.5, color: Colors.black54),
              ),
            ),
            Flexible(
              child: async.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.commonErrorDetail('$e')),
                ),
                data: (rows) {
                  final list = [
                    for (final r in rows)
                      if (r is Map) Map<String, dynamic>.from(r),
                  ];
                  if (list.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.asnRequestsEmpty,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView(
                    shrinkWrap: true,
                    children: [
                      for (final r in list)
                        AdminRequestTile(programId: programId, row: r),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 요구 한 줄 — 누가, 무엇을, 메모. 오른쪽에서 상태를 고른다.
class AdminRequestTile extends ConsumerWidget {
  const AdminRequestTile({
    super.key,
    required this.programId,
    required this.row,
  });

  final String programId;
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final what = row['kind'] == 'language'
        ? l10n.crqSummaryLanguage(studyLanguagesLabel(row['languages']))
        : row['aboutRoom'] == true
        ? l10n.crqSummaryWithRoom('${row['targetName'] ?? ''}')
        : l10n.crqSummaryWithGroup('${row['targetName'] ?? ''}');
    final note = '${row['note'] ?? ''}'.trim();
    final status = '${row['status'] ?? 'open'}';

    String label(String s) => switch (s) {
      'done' => l10n.crqStatusDone,
      'dismissed' => l10n.crqStatusDismissed,
      _ => l10n.crqStatusOpen,
    };

    Future<void> set(String s) async {
      try {
        await ApiClient.setChangeRequestStatus(programId, '${row['id']}', s);
      } on ApiException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red),
          );
        }
      }
      ref.invalidate(programChangeRequestsProvider(programId));
    }

    return ListTile(
      title: Text('${row['requester'] ?? ''}'),
      subtitle: Text(note.isEmpty ? what : '$what\n“$note”'),
      isThreeLine: note.isNotEmpty,
      trailing: PopupMenuButton<String>(
        onSelected: set,
        itemBuilder: (_) => [
          for (final s in const ['open', 'done', 'dismissed'])
            CheckedPopupMenuItem(
              value: s,
              checked: s == status,
              child: Text(label(s)),
            ),
        ],
        child: Chip(
          label: Text(label(status), style: const TextStyle(fontSize: 12)),
          backgroundColor: status == 'open' ? Colors.amber[100] : null,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}
