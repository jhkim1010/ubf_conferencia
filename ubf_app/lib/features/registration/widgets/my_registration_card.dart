import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/api_client.dart';
import '../../../core/utils/money.dart';
import '../../program/providers/program_provider.dart';
import '../../retreat/retreat_phase.dart';
import '../providers/registration_provider.dart';
import 'cancel_sheet.dart';

/// 첫 화면의 "내 수양회"(082).
///
/// 예전에는 등록을 다시 보려면 UUID 를 넣거나 최근 목록을 눌러 등록 흐름을
/// 처음부터 넘겨야 했고, 참석 취소는 그 끝의 확인 화면 맨 아래에만 있었다.
/// 못 가게 된 사람이 취소할 길을 못 찾아 담당자에게 전화했다. 여기서 바로
/// 보고, 고치고, 취소하고, 취소한 뒤에도 환불이 어디까지 왔는지 본다.
class MyRegistrationsSection extends ConsumerWidget {
  const MyRegistrationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final rows = ref.watch(myRegistrationsProvider).valueOrNull ?? const [];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.myRegTitle, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final r in rows.whereType<Map>())
            MyRegistrationCard(row: Map<String, dynamic>.from(r)),
        ],
      ),
    );
  }
}

String _day(BuildContext context, Object? iso) {
  final d = DateTime.tryParse('${iso ?? ''}');
  if (d == null) return '';
  return DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(d.toLocal());
}

/// 수양회 시작·끝 같은 DATE 칸. 시각이 없는 날짜라 시간대를 바꾸지 않는다.
///
/// 서버는 `2027-01-21T00:00:00.000Z` 꼴로 보낸다. [_day] 처럼 기기 시간대로
/// 바꾸면 아르헨티나(UTC-3)에서는 1월 20일로 하루 앞당겨 보였다(2026-12-30
/// 확인 — 실제는 21~24일). 취소·환불 시각은 진짜 시각이라 [_day] 가 맞다.
String _date(BuildContext context, Object? raw) {
  final d = dayOf(raw);
  if (d == null) return '';
  return DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(d);
}

class MyRegistrationCard extends ConsumerWidget {
  const MyRegistrationCard({super.key, required this.row});

  final Map<String, dynamic> row;

  String get _programId => row['program_id'] as String;

  /// 낸 돈 — 확인됐거나 확인 중인 것. 없으면 null.
  num? get _paid {
    final pay = (row['payment'] as Map?) ?? const {};
    if (pay['status'] != 'confirmed' && pay['status'] != 'pending') {
      return null;
    }
    final v = Money.parse(pay['amount']) ?? 0;
    return v > 0 ? v : null;
  }

  void _refresh(WidgetRef ref) {
    ref.invalidate(myRegistrationsProvider);
    ref.invalidate(registrationProvider(_programId));
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final currency = Currency.of(row['currency'] as String?);
    final paid = _paid;
    final choice = await showCancelSheet(
      context,
      heads: (row['heads'] as num?)?.toInt() ?? 1,
      paidText: paid == null ? null : currency.format(paid),
      onEditInstead: () => context.push('/registration/$_programId'),
    );
    if (choice == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiClient.cancelMyRegistration(
        _programId,
        reason: choice.note,
        reasonCode: choice.code,
      );
      _refresh(ref);
      messenger.showSnackBar(SnackBar(content: Text(l10n.cancelAttendDone)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : '$e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// 다시 참석 — 제출을 다시 한다. 투어 정원·마감 같은 검사는 서버가
  /// 제출 때 하던 그대로 한다.
  Future<void> _rejoin(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.myRegRejoin),
        content: Text(l10n.myRegRejoinHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.myRegRejoin),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiClient.submitRegistration(_programId);
      _refresh(ref);
      messenger.showSnackBar(SnackBar(content: Text(l10n.myRegRejoinDone)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : '$e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final currency = Currency.of(row['currency'] as String?);
    final cancelled = row['cancelled_at'] != null;
    final heads = (row['heads'] as num?)?.toInt() ?? 1;
    final pay = (row['payment'] as Map?) ?? const {};
    final start = _date(context, row['start_date']);
    final end = _date(context, row['end_date']);
    final where = [
      '${row['location'] ?? ''}'.trim(),
      [start, end].where((e) => e.isNotEmpty).toSet().join('–'),
    ].where((e) => e.isNotEmpty).join(' · ');
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget chip(String text, Color bg, Color fg) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, color: fg, fontWeight: FontWeight.w500),
      ),
    );

    final reason = cancelReasonLine(l10n, row);
    final paid = _paid;
    final refunded = row['refunded_at'] != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${row['program_name'] ?? ''}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: cancelled ? muted : null,
              ),
            ),
            if (where.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(where, style: TextStyle(color: muted)),
              ),
            const SizedBox(height: 12),
            if (!cancelled) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  row['submitted'] == true
                      ? chip(
                          l10n.myRegSubmitted,
                          const Color(0xFFE3F3E8),
                          const Color(0xFF1E6B3A),
                        )
                      : chip(
                          l10n.myRegDraft,
                          const Color(0xFFEEF0F3),
                          const Color(0xFF3A424B),
                        ),
                  if (pay['status'] == 'confirmed')
                    chip(
                      l10n.myRegPayConfirmed,
                      const Color(0xFFE3F3E8),
                      const Color(0xFF1E6B3A),
                    )
                  else if (pay['status'] == 'pending')
                    chip(
                      l10n.myRegPayPending,
                      const Color(0xFFFFF1DC),
                      const Color(0xFF8A4B00),
                    ),
                  if (heads > 1)
                    chip(
                      l10n.myRegHeads(heads),
                      const Color(0xFFEEF0F3),
                      const Color(0xFF3A424B),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => context.push('/registration/$_programId'),
                child: Text(l10n.myRegOpen),
              ),
              // 제출 전이면 취소할 것이 없다 — 그냥 안 내면 된다.
              if (row['submitted'] == true) ...[
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.myRegCantGo,
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFB3261E),
                      ),
                      icon: const Icon(Icons.event_busy, size: 18),
                      label: Text(
                        l10n.cancelAttend,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => _cancel(context, ref),
                    ),
                  ],
                ),
              ],
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECEA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.myRegCancelled(_day(context, row['cancelled_at'])),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8C1D18),
                      ),
                    ),
                    if (reason.isNotEmpty)
                      Text(
                        l10n.myRegReason(reason),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5A1712),
                        ),
                      ),
                  ],
                ),
              ),
              if (refunded || paid != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        refunded ? Icons.check_circle_outline : Icons.schedule,
                        size: 20,
                        color: refunded
                            ? const Color(0xFF1E6B3A)
                            : const Color(0xFF8A4B00),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          refunded
                              ? l10n.myRegRefunded(
                                  currency.format(
                                    Money.parse(row['refunded_amount']) ?? 0,
                                  ),
                                  _day(context, row['refunded_at']),
                                )
                              : l10n.myRegRefundWaiting(currency.format(paid)),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => _rejoin(context, ref),
                child: Text(l10n.myRegRejoin),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.myRegRejoinHint,
                style: TextStyle(fontSize: 12, color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
