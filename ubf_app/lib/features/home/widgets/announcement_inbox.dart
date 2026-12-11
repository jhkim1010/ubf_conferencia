import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mana/l10n/app_localizations.dart';
import '../../../core/utils/api_client.dart';
import '../../assignment/providers/assignment_provider.dart';
import 'special_message.dart';

// 공지함 (083).
//
// 공지는 푸시로만 나갔고, 기기를 등록한 사람이 없으면 아무에게도 닿지
// 않았다. 이제 보낸 순간의 받는 사람이 서버에 적히고, 그 사람은 홈에서 읽는다.
// 받은 것이 없으면 아무것도 보이지 않는다.

/// 그 사람의 언어로 — 담당자가 적은 원문, 기계가 옮긴 말이 있으면 그것.
String announcementText(Map<String, dynamic> a, String field, String lang) {
  final m = a['${field}_i18n'];
  if (m is Map) {
    final v = '${m[lang] ?? ''}'.trim();
    if (v.isNotEmpty) return v;
  }
  return '${a[field] ?? ''}'.trim();
}

class AnnouncementInbox extends ConsumerWidget {
  const AnnouncementInbox({super.key});

  /// 홈에 펼쳐 두는 수. 나머지는 "모두 보기" 로.
  static const shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final rows = (ref.watch(myAnnouncementsProvider).valueOrNull ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    // 확인하지 않은 특별 메시지(085)는 화면 전체로 먼저 띄운다.
    maybeShowSpecialMessage(context, rows);
    if (rows.isEmpty) return const SizedBox.shrink();
    final unread = rows.where((a) => a['read_at'] == null).length;

    Future<void> markAll() async {
      try {
        await ApiClient.markAnnouncementsRead();
      } on ApiException catch (_) {
        // 읽음 표시가 안 돼도 읽는 데는 지장이 없다.
      }
      ref.invalidate(myAnnouncementsProvider);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.campaign_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.inboxTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (unread > 0) ...[
                    const SizedBox(width: 8),
                    _Badge(l10n.inboxNew(unread)),
                  ],
                  const Spacer(),
                  if (unread > 0)
                    TextButton(
                      onPressed: markAll,
                      child: Text(l10n.inboxMarkAll),
                    ),
                ],
              ),
              for (final a in rows.take(shown)) _Item(a: a),
              if (rows.length > shown)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _showAll(context, rows),
                    child: Text(l10n.inboxShowAll(rows.length)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAll(BuildContext context, List<Map<String, dynamic>> rows) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(12),
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                AppLocalizations.of(ctx)!.inboxTitle,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            for (final a in rows) _Item(a: a),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge(this.text);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    ),
  );
}

/// 공지 한 줄. 누르면 다 펼쳐 읽고, 그때 읽음으로 적는다.
class _Item extends ConsumerWidget {
  final Map<String, dynamic> a;
  const _Item({required this.a});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    final title = announcementText(a, 'title', lang);
    final body = announcementText(a, 'body', lang);
    final unread = a['read_at'] == null;
    final when = DateTime.tryParse('${a['sent_at'] ?? ''}')?.toLocal();
    final meta = [
      '${a['program_name'] ?? ''}',
      if (when != null)
        DateFormat.MMMd(
          Localizations.localeOf(context).toLanguageTag(),
        ).add_Hm().format(when),
    ].where((s) => s.isNotEmpty).join(' · ');

    Future<void> open() async {
      // 아직 확인하지 않은 특별 메시지는 확인을 받는 화면으로 연다(085).
      if (a['is_special'] == true && a['acked_at'] == null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => SpecialMessageScreen(a: a),
          ),
        );
        return;
      }
      if (unread) {
        try {
          await ApiClient.markAnnouncementsRead(['${a['id']}']);
          ref.invalidate(myAnnouncementsProvider);
        } on ApiException catch (_) {}
      }
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title.isNotEmpty ? title : '${a['program_name'] ?? ''}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SelectableText(body),
                const SizedBox(height: 12),
                Text(
                  meta,
                  style: TextStyle(fontSize: 11.5, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
            ),
          ],
        ),
      );
    }

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 4, right: 8),
      leading: Icon(
        Icons.circle,
        size: 9,
        color: unread
            ? Theme.of(context).colorScheme.primary
            : Colors.transparent,
      ),
      minLeadingWidth: 10,
      title: Text(
        title.isNotEmpty ? '$title — $body' : body,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: unread ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      subtitle: Text(meta, style: const TextStyle(fontSize: 11.5)),
      onTap: open,
    );
  }
}
