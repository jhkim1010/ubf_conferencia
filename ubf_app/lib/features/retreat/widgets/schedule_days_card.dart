import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../providers/retreat_provider.dart';

// 수양회 프로그램 — 날짜 단추를 누르면 그날 순서 (2026-12).
//
// 참가자가 홈에서 바로 "그날 몇 시에 무엇이 있는지" 를 본다(사용자 시안,
// 2026-12-30). 전체 일정 화면은 오른쪽 위 링크로 그대로 간다. 날짜는
// 일정에 올라온 순서들의 날짜에서 뽑는다 — 수양회 기간 중 순서가 없는 날은
// 단추를 만들어도 비어 있을 뿐이다.

const _ink = Color(0xFF1E3257);
const _muted = Color(0xFF5A6275);
const _line = Color(0xFFEEF0F5);
const _chipLine = Color(0xFFD5DAE6);

class ScheduleDaysCard extends ConsumerStatefulWidget {
  const ScheduleDaysCard({super.key, required this.programId});

  final String programId;

  @override
  ConsumerState<ScheduleDaysCard> createState() => _ScheduleDaysCardState();
}

class _ScheduleDaysCardState extends ConsumerState<ScheduleDaysCard> {
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final raw =
        ref.watch(retreatSchedulesProvider(widget.programId)).valueOrNull ??
        const [];
    final byDay = scheduleByDay(raw);
    final days = byDay.keys.toList()..sort();

    // 고른 날이 없으면 오늘, 오늘이 기간 밖이면 첫날.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = _picked != null && byDay.containsKey(_picked)
        ? _picked!
        : (byDay.containsKey(today) ? today : days.firstOrNull);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.rtProgram,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.push('/program/${widget.programId}/schedule'),
                  child: Text(l10n.rtFullSchedule),
                ),
              ],
            ),
            if (days.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  l10n.rtNoSchedule,
                  style: const TextStyle(color: _muted, fontSize: 13.5),
                ),
              )
            else ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  for (var i = 0; i < days.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _DayChip(
                        date: DateFormat.Md(locale).format(days[i]),
                        weekday: DateFormat.E(locale).format(days[i]),
                        selected: days[i] == day,
                        onTap: () => setState(() => _picked = days[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              for (final s in byDay[day] ?? const <ScheduleEntry>[])
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: _line)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 52,
                        child: Text(
                          DateFormat.Hm(locale).format(s.at),
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (s.description.isNotEmpty)
                              Text(
                                s.description,
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.weekday,
    required this.selected,
    required this.onTap,
  });

  final String date;
  final String weekday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : _ink;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? _ink : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: selected ? _ink : _chipLine),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  date,
                  style: TextStyle(
                    color: fg,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(weekday, style: TextStyle(color: fg, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 일정 한 줄.
class ScheduleEntry {
  const ScheduleEntry(this.at, this.title, this.description);

  final DateTime at;
  final String title;
  final String description;
}

/// 일정을 (내 기기 시각으로) 날짜별로 모은다. 날마다 시각순.
Map<DateTime, List<ScheduleEntry>> scheduleByDay(List<dynamic> raw) {
  final out = <DateTime, List<ScheduleEntry>>{};
  for (final s in raw.whereType<Map>()) {
    final at = DateTime.tryParse('${s['scheduled_at'] ?? ''}')?.toLocal();
    if (at == null) continue;
    final day = DateTime(at.year, at.month, at.day);
    (out[day] ??= []).add(
      ScheduleEntry(
        at,
        '${s['title'] ?? ''}'.trim(),
        '${s['description'] ?? ''}'.trim(),
      ),
    );
  }
  for (final list in out.values) {
    list.sort((a, b) => a.at.compareTo(b.at));
  }
  return out;
}
