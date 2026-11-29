import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/api_client.dart';
import '../../../core/utils/money.dart';
import '../../program/providers/program_provider.dart';
import '../../registration/widgets/cancel_sheet.dart';

/// 취소한 사람 · 환불 · 기록(076·082).
///
/// 명단에서 빠진 사람도 **사라지면 안 된다.** 낸 돈을 돌려줘야 하고, 마음을
/// 바꾼 사람은 되살려야 한다. 담당자와 공동 관리자가 여럿 손대므로 누가
/// 취소했고 누가 되살렸고 누가 돌려줬는지를 기록으로 보여 준다 — 되살린
/// 사람은 이 목록에서 빠지므로 기록이 아니면 남지 않는다.
class CancelledScreen extends ConsumerWidget {
  const CancelledScreen({super.key, required this.programId});

  final String programId;

  void _refresh(WidgetRef ref) {
    ref.invalidate(programCancelledProvider(programId));
    ref.invalidate(programCancelLogProvider(programId));
    ref.invalidate(programRegistrationsProvider(programId));
    ref.invalidate(programStatsProvider(programId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(programCancelledProvider(programId));
    final log =
        (ref.watch(programCancelLogProvider(programId)).valueOrNull ?? const [])
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
    final program = ref.watch(programByIdProvider(programId)).valueOrNull;
    final currency = Currency.of(program?['currency'] as String?);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          async.valueOrNull == null
              ? l10n.cancelledListTitle
              : '${l10n.cancelledListTitle} · ${async.valueOrNull!.length}',
        ),
        actions: [
          IconButton(
            tooltip: l10n.cxlLog,
            icon: const Icon(Icons.history),
            onPressed: () => _showLog(context, log, null),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.commonErrorDetail('$e'))),
        data: (raw) {
          final rows = raw
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
          var owed = 0.0;
          var owedPeople = 0;
          var freed = 0;
          for (final r in rows) {
            freed += (r['heads'] as num?)?.toInt() ?? 1;
            final paid = paidOf(r);
            if (paid != null && r['refunded_at'] == null) {
              owed += paid;
              owedPeople++;
            }
          }
          return RefreshIndicator(
            onRefresh: () async => _refresh(ref),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: l10n.cxlToRefund,
                        value: currency.format(owed),
                        sub: l10n.cxlToRefundSub(owedPeople),
                        color: owed > 0 ? const Color(0xFF8A4B00) : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Stat(
                        label: l10n.cxlFreed,
                        value: l10n.myRegHeads(freed),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.cancelRestoreHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text(l10n.cancelledListEmpty)),
                  ),
                for (final r in rows)
                  _PersonCard(
                    row: r,
                    currency: currency,
                    log: log
                        .where((e) => e['registration_id'] == r['id'])
                        .toList(),
                    onRefund: () => _refund(context, ref, r, currency),
                    onUndoRefund: () => _undoRefund(context, ref, r),
                    onRestore: () => _restore(context, ref, r),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() call,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await call();
      _refresh(ref);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : '$e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _refund(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> r,
    Currency currency,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final paid = paidOf(r) ?? 0;
    final ctl = TextEditingController(
      text: paid == paid.roundToDouble()
          ? '${paid.toInt()}'
          : paid.toStringAsFixed(2),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cxlMarkRefundTitle),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.cxlRefundAmount,
            prefixText: '${currency.symbol} ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.cxlMarkRefund),
          ),
        ],
      ),
    );
    final amount = num.tryParse(ctl.text.trim().replaceAll(',', '.'));
    ctl.dispose();
    if (ok != true || !context.mounted) return;
    await _run(
      context,
      ref,
      () => ApiClient.markRefund(programId, r['id'] as String, amount: amount),
    );
  }

  Future<void> _undoRefund(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> r,
  ) => _run(context, ref, () => ApiClient.undoRefund(programId, r['id']));

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> r,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${r['name'] ?? r['real_name'] ?? ''}'),
        content: Text(l10n.cancelRestoreHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.cancelRestore),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await _run(
      context,
      ref,
      () => ApiClient.restoreRegistrationAdmin(programId, r['id'] as String),
    );
  }

  /// 기록 전체, 또는 한 사람 것만.
  void _showLog(
    BuildContext context,
    List<Map<String, dynamic>> log,
    String? title,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final program = ProviderScope.containerOf(
      context,
    ).read(programByIdProvider(programId)).valueOrNull;
    final currency = Currency.of(program?['currency'] as String?);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(
                title ?? l10n.cxlLog,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (log.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l10n.cxlLogEmpty),
                ),
              for (final e in log)
                CancelLogLine(entry: e, currency: currency, showName: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// 돌려줄 대상이 되는 낸 돈 — 입금이 확인된 것만(서버 refund 기본값과 같다).
num? paidOf(Map<String, dynamic> r) {
  final pay = (r['payment'] as Map?) ?? const {};
  if (pay['status'] != 'confirmed') return null;
  final v = Money.parse(pay['amount']) ?? 0;
  return v > 0 ? v : null;
}

String _day(BuildContext context, Object? iso) {
  final d = DateTime.tryParse('${iso ?? ''}');
  if (d == null) return '';
  return DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(d.toLocal());
}

String cancelRoleLabel(AppLocalizations l10n, Object? role) => switch (role) {
  'self' => l10n.cxlRoleSelf,
  'owner' => l10n.cxlRoleOwner,
  'co_admin' => l10n.cxlRoleCoAdmin,
  'director' => l10n.cxlRoleDirector,
  _ => '',
};

String cancelActionLabel(
  AppLocalizations l10n,
  Map<String, dynamic> e,
  Currency currency,
) => switch (e['action']) {
  'cancel' => l10n.cxlActCancel,
  'restore' => l10n.cxlActRestore,
  'resubmit' => l10n.cxlActResubmit,
  'refund' => l10n.cxlActRefund(currency.format(Money.parse(e['amount']) ?? 0)),
  'refund_undo' => l10n.cxlActRefundUndo,
  _ => '${e['action'] ?? ''}',
};

/// 기록 한 줄 — 언제 · 누가(자리) · 무엇을 · 왜.
class CancelLogLine extends StatelessWidget {
  const CancelLogLine({
    super.key,
    required this.entry,
    required this.currency,
    this.showName = false,
  });

  final Map<String, dynamic> entry;
  final Currency currency;

  /// 전체 기록에서는 누구의 일인지도 적는다.
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final at = DateTime.tryParse('${entry['created_at'] ?? ''}')?.toLocal();
    final when = at == null
        ? ''
        : DateFormat.MMMd(
            Localizations.localeOf(context).toLanguageTag(),
          ).add_Hm().format(at);
    final role = cancelRoleLabel(l10n, entry['by_role']);
    final who = [
      '${entry['by_name'] ?? ''}'.trim(),
      if (role.isNotEmpty) '($role)',
    ].where((s) => s.isNotEmpty).join(' ');
    final reason = cancelReasonLine(l10n, {
      'cancel_reason_code': entry['reason_code'],
      'cancel_reason': entry['reason'],
    });
    final isCancel = entry['action'] == 'cancel';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            switch (entry['action']) {
              'cancel' => Icons.event_busy,
              'refund' || 'refund_undo' => Icons.payments_outlined,
              _ => Icons.undo,
            },
            size: 18,
            color: isCancel ? const Color(0xFFB3261E) : theme.hintColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    if (showName) '${entry['name'] ?? ''}',
                    cancelActionLabel(l10n, entry, currency),
                  ].where((s) => s.isNotEmpty).join(' — '),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  [when, who].where((s) => s.isNotEmpty).join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                if (reason.isNotEmpty)
                  Text(reason, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.sub, this.color});

  final String label;
  final String value;
  final String? sub;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            if (sub != null) Text(sub!, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.row,
    required this.currency,
    required this.log,
    required this.onRefund,
    required this.onUndoRefund,
    required this.onRestore,
  });

  final Map<String, dynamic> row;
  final Currency currency;
  final List<Map<String, dynamic>> log;
  final VoidCallback onRefund;
  final VoidCallback onUndoRefund;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final heads = (row['heads'] as num?)?.toInt() ?? 1;
    final by = row['cancelled_by_self'] == true
        ? l10n.cancelledBySelf
        : l10n.cancelledBy('${row['cancelled_by_name'] ?? ''}');
    final reason = cancelReasonLine(l10n, row);
    final paid = paidOf(row);
    final refunded = row['refunded_at'] != null;

    Widget pill(String text, Color bg, Color fg) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, color: fg, fontWeight: FontWeight.w500),
      ),
    );

    return Card(
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: '${row['name'] ?? row['real_name'] ?? ''}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                      children: [
                        if (heads > 1)
                          TextSpan(
                            text: '  +${heads - 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 13,
                              color: theme.hintColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    _day(context, row['cancelled_at']),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [by, if (reason.isNotEmpty) reason].join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 18),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                if (refunded)
                  pill(
                    l10n.cxlRefunded(
                      currency.format(Money.parse(row['refunded_amount']) ?? 0),
                      _day(context, row['refunded_at']),
                    ),
                    const Color(0xFFE3F3E8),
                    const Color(0xFF1E6B3A),
                  )
                else if (paid != null)
                  pill(
                    l10n.cxlPaidWaiting(currency.format(paid)),
                    const Color(0xFFFFF1DC),
                    const Color(0xFF8A4B00),
                  ),
                if (!refunded && paid != null)
                  OutlinedButton(
                    onPressed: onRefund,
                    child: Text(l10n.cxlMarkRefund),
                  ),
                if (refunded)
                  TextButton(
                    onPressed: onUndoRefund,
                    child: Text(l10n.cxlUndoRefund),
                  ),
                TextButton(
                  onPressed: onRestore,
                  child: Text(l10n.cancelRestore),
                ),
              ],
            ),
            if (log.isNotEmpty)
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    '${l10n.cxlLog} (${log.length})',
                    style: theme.textTheme.labelLarge,
                  ),
                  children: [
                    for (final e in log)
                      CancelLogLine(entry: e, currency: currency),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
