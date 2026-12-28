import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/api_client.dart';
import '../../../core/utils/study_language.dart';
import '../providers/retreat_provider.dart';

// 「변경을 요구합니다」(090, 2026-12).
//
// 내 방·내 조 아래. 참가자가 담당자에게 남기는 부탁이다:
//   말씀 공부 — 언어를 바꾸고 싶습니다 / 누구와 같이 있고 싶습니다
//   숙소     — 누구와 같이 있고 싶습니다
//
// buddy_requests(같이 공부할 사람 지목)와 다르다 — 상대는 모르고, 수락도
// 필요 없고, 자동 배정에 바로 반영되지도 않는다. 담당자가 보고 손으로 옮긴다.

const _studyLangs = ['ko', 'es', 'en', 'pt'];

class ChangeRequestSection extends ConsumerWidget {
  const ChangeRequestSection({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mine = ref.watch(myChangeRequestsProvider(programId)).valueOrNull;
    final rows = [
      for (final r in mine ?? const [])
        if (r is Map) Map<String, dynamic>.from(r),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_note, size: 20),
          label: Text(l10n.crqButton),
          onPressed: () => _pick(context, ref),
        ),
        if (rows.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l10n.crqMine,
            style: const TextStyle(fontSize: 12, color: Color(0xFF5A6275)),
          ),
          for (final r in rows) _RequestRow(programId: programId, row: r),
        ],
      ],
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                l10n.crqTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.crqPrivacyNote,
                style: const TextStyle(fontSize: 12.5, color: Colors.black54),
              ),
            ),
            _header(l10n.crqSectionGroup),
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(l10n.crqLanguage),
              onTap: () => Navigator.pop(ctx, 'language'),
            ),
            ListTile(
              leading: const Icon(Icons.group_add_outlined),
              title: Text(l10n.crqWith),
              onTap: () => Navigator.pop(ctx, 'withGroup'),
            ),
            _header(l10n.crqSectionRoom),
            ListTile(
              leading: const Icon(Icons.bed_outlined),
              title: Text(l10n.crqWith),
              onTap: () => Navigator.pop(ctx, 'withRoom'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => _RequestDialog(programId: programId, choice: choice),
    );
    if (sent == true && context.mounted) {
      ref.invalidate(myChangeRequestsProvider(programId));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.crqSent)));
    }
  }

  static Widget _header(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, color: Color(0xFF5A6275)),
    ),
  );
}

/// 언어 고르기, 또는 같이 있고 싶은 분 이름 적기.
class _RequestDialog extends StatefulWidget {
  const _RequestDialog({required this.programId, required this.choice});

  final String programId;

  /// 'language' | 'withGroup' | 'withRoom'
  final String choice;

  @override
  State<_RequestDialog> createState() => _RequestDialogState();
}

class _RequestDialogState extends State<_RequestDialog> {
  final _name = TextEditingController();
  final _note = TextEditingController();
  final _langs = <String>{};
  String? _error;
  bool _busy = false;

  bool get _isLanguage => widget.choice == 'language';

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isLanguage && _langs.isEmpty) {
      setState(() => _error = l10n.crqNeedLanguage);
      return;
    }
    if (!_isLanguage && _name.text.trim().isEmpty) {
      setState(() => _error = l10n.crqNeedName);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final note = _note.text.trim();
      await ApiClient.createChangeRequest(
        widget.programId,
        kind: _isLanguage ? 'language' : 'with',
        languages: [
          for (final l in _studyLangs)
            if (_langs.contains(l)) l,
        ],
        aboutGroup: widget.choice == 'withGroup',
        aboutRoom: widget.choice == 'withRoom',
        targetName: _isLanguage ? null : _name.text.trim(),
        note: note.isEmpty ? null : note,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (widget.choice) {
      'language' => '${l10n.crqSectionGroup} · ${l10n.crqLanguage}',
      'withGroup' => '${l10n.crqSectionGroup} · ${l10n.crqWith}',
      _ => '${l10n.crqSectionRoom} · ${l10n.crqWith}',
    };
    return AlertDialog(
      title: Text(title, style: const TextStyle(fontSize: 17)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isLanguage) ...[
              Text(l10n.crqLanguagePick),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final l in _studyLangs)
                    FilterChip(
                      label: Text(studyLanguageLabel(l)),
                      selected: _langs.contains(l),
                      onSelected: (on) =>
                          setState(() => on ? _langs.add(l) : _langs.remove(l)),
                    ),
                ],
              ),
            ] else
              TextField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.crqWithName),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              maxLength: 300,
              decoration: InputDecoration(labelText: l10n.crqNote),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _send,
          child: Text(l10n.crqSend),
        ),
      ],
    );
  }
}

/// 보낸 요구 한 줄 — 무엇을, 지금 어떤 상태인지. 확인 전이면 거둘 수 있다.
class _RequestRow extends ConsumerWidget {
  const _RequestRow({required this.programId, required this.row});

  final String programId;
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final summary = row['kind'] == 'language'
        ? l10n.crqSummaryLanguage(studyLanguagesLabel(row['languages']))
        : row['aboutRoom'] == true
        ? l10n.crqSummaryWithRoom('${row['targetName'] ?? ''}')
        : l10n.crqSummaryWithGroup('${row['targetName'] ?? ''}');
    final status = switch (row['status']) {
      'done' => l10n.crqStatusDone,
      'dismissed' => l10n.crqStatusDismissed,
      _ => l10n.crqStatusOpen,
    };
    final open = row['status'] == 'open';
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(summary, style: const TextStyle(fontSize: 13.5)),
      subtitle: Text(status),
      trailing: open
          ? TextButton(
              onPressed: () async {
                try {
                  await ApiClient.withdrawChangeRequest(
                    programId,
                    '${row['id']}',
                  );
                } catch (_) {}
                ref.invalidate(myChangeRequestsProvider(programId));
              },
              child: Text(l10n.crqWithdraw),
            )
          : null,
    );
  }
}
