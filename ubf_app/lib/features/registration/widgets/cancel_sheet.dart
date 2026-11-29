import 'package:flutter/material.dart';
import 'package:mana/l10n/app_localizations.dart';

/// 참석 취소 확인 창(076·082) — 참가자와 담당자가 **같은 창**을 쓴다.
///
/// 둘이 따로 있으면 한쪽에만 "몇 명만 못 오면 취소하지 말고 빼 주세요" 가
/// 들어가는 식으로 어긋난다. 담당자 판은 [adminName] 을 준다.
///
/// 돌려받은 값이 null 이면 그대로 둔 것이다.
class CancelChoice {
  const CancelChoice({this.code, this.note});

  /// 고른 이유 — [cancelReasonCodes] 가운데 하나.
  final String? code;

  /// 적은 말.
  final String? note;
}

/// 서버 cancel_reason.js 의 CANCEL_REASON_CODES 와 같은 순서·같은 값.
const cancelReasonCodes = [
  'health',
  'schedule',
  'cost',
  'visa',
  'family',
  'other',
];

String? cancelReasonLabel(AppLocalizations l10n, Object? code) =>
    switch (code) {
      'health' => l10n.cxReasonHealth,
      'schedule' => l10n.cxReasonSchedule,
      'cost' => l10n.cxReasonCost,
      'visa' => l10n.cxReasonVisa,
      'family' => l10n.cxReasonFamily,
      'other' => l10n.cxReasonOther,
      _ => null,
    };

/// 이유 한 줄 — 고른 것과 적은 것을 잇는다.
String cancelReasonLine(AppLocalizations l10n, Map<String, dynamic> row) {
  final picked = cancelReasonLabel(l10n, row['cancel_reason_code']);
  final note = '${row['cancel_reason'] ?? ''}'.trim();
  return [?picked, if (note.isNotEmpty) note].join(' · ');
}

const _danger = Color(0xFFB3261E);

Future<CancelChoice?> showCancelSheet(
  BuildContext context, {
  required int heads,
  String? paidText,
  String? adminName,
  VoidCallback? onEditInstead,
}) {
  return showModalBottomSheet<CancelChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CancelSheet(
      heads: heads,
      paidText: paidText,
      adminName: adminName,
      onEditInstead: onEditInstead,
    ),
  );
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet({
    required this.heads,
    this.paidText,
    this.adminName,
    this.onEditInstead,
  });

  final int heads;
  final String? paidText;
  final String? adminName;
  final VoidCallback? onEditInstead;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  final _note = TextEditingController();
  String? _code;

  /// "동반자 가운데 몇 명만" 을 골랐다 — 취소가 아니라 고치기로 보낸다.
  bool _some = false;

  bool get _admin => widget.adminName != null;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    Widget who(bool some, String label) {
      final on = _some == some;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: on ? _danger : theme.dividerColor,
              width: on ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _some = some),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(
                    on ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: on ? _danger : theme.hintColor,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(label)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget effect(String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: _danger)),
          Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
        ],
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _admin ? l10n.cxTitleAdmin(widget.adminName!) : l10n.cxTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            if (widget.heads > 1) ...[
              Text(
                l10n.cxWho,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 8),
              who(false, l10n.cxWhoAll(widget.heads)),
              who(true, l10n.cxWhoSome),
              if (_some) ...[
                Text(_admin ? l10n.cxWhoSomeHintAdmin : l10n.cxWhoSomeHint),
                if (widget.onEditInstead != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l10n.cxGoEdit),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onEditInstead!();
                      },
                    ),
                  ),
              ],
              const SizedBox(height: 12),
            ],
            if (!_some) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cxWhatHappens,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    effect(l10n.cxEffectSeats),
                    effect(_admin ? l10n.cxEffectKeepAdmin : l10n.cxEffectKeep),
                    if (widget.paidText != null)
                      effect(
                        _admin
                            ? l10n.cxEffectMoneyAdmin(widget.paidText!)
                            : l10n.cxEffectMoney(widget.paidText!),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.cxReasonTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in cancelReasonCodes)
                    ChoiceChip(
                      label: Text(cancelReasonLabel(l10n, c)!),
                      selected: _code == c,
                      onSelected: (on) => setState(() => _code = on ? c : null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: _admin ? l10n.cxNoteLabelAdmin : l10n.cxNoteLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancelAttendKeep),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _danger,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    // 몇 명만 못 오는 경우는 취소가 아니다.
                    onPressed: _some
                        ? null
                        : () {
                            final note = _note.text.trim();
                            Navigator.pop(
                              context,
                              CancelChoice(
                                code: _code,
                                note: note.isEmpty ? null : note,
                              ),
                            );
                          },
                    child: Text(l10n.cxConfirm(widget.heads)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
