import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/flight_moment.dart';
import '../../../core/utils/service_role_label.dart';
import '../../program/providers/program_provider.dart';
import '../providers/retreat_provider.dart';
import '../retreat_phase.dart';
import 'change_request_section.dart';
import 'my_people_card.dart';
import 'schedule_days_card.dart';
import 'travel_day_card.dart';

const _brand = Color(0xFF2F4A7A);
const _brandDeep = Color(0xFF1E3257);
const _onBrandMuted = Color(0xFFD5DDEC);
const _brandTile = Color(0xFF3E5B8E);
const _muted = Color(0xFF5A6275);
const _line = Color(0xFFEEF0F5);
const _amberBg = Color(0xFFFFF4E5);
const _amberLine = Color(0xFFF3C98B);
const _amberInk = Color(0xFF5C2E00);
const _amberStrong = Color(0xFFB35C00);

/// 참가자 홈 맨 위 — 수양회 이틀 전부터 끝날 때까지(2026-12).
///
/// 이 기간이 아니면 아무것도 그리지 않는다. 그 밖의 홈(공지함, 내 수양회,
/// 봉사 부탁…)은 아래에 그대로 남는다 — 화면을 통째로 바꾸면 등록을 고치거나
/// 취소할 길이 사라진다.
class RetreatNowSection extends ConsumerWidget {
  const RetreatNowSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(myRegistrationsProvider).valueOrNull ?? const [];
    final now = DateTime.now();

    // 진행 중인 수양회가 먼저, 없으면 곧 시작하는 것.
    Map<String, dynamic>? pick;
    RetreatWindow? win;
    for (final r in rows.whereType<Map>()) {
      if (r['cancelled_at'] != null || r['submitted'] != true) continue;
      final w = retreatWindow(
        start: r['start_date'],
        end: r['end_date'],
        now: now,
      );
      if (w == null) continue;
      // live > prep > travel 순. 같은 갈래면 먼저 시작하는 것.
      final better =
          win == null ||
          w.phase.index > win.phase.index ||
          (w.phase == win.phase && w.start.isBefore(win.start));
      if (better) {
        pick = Map<String, dynamic>.from(r);
        win = w;
      }
    }
    // 이틀 전보다 이른 수양회(2026-12-30 시안) — 프로그램은 늘, 숙소·분반은
    // 담당자가 공개한 뒤에(091) 보인다. 끝난 수양회는 빼고, 곧 시작하는 것
    // 하나.
    final today = DateTime(now.year, now.month, now.day);
    Map<String, dynamic>? published;
    for (final r in rows.whereType<Map>()) {
      if (r['cancelled_at'] != null || r['submitted'] != true) continue;
      final end = dayOf(r['end_date']) ?? dayOf(r['start_date']);
      if (end == null || end.isBefore(today)) continue;
      final start = dayOf(r['start_date']);
      final best = published == null ? null : dayOf(published['start_date']);
      if (best == null || (start != null && start.isBefore(best))) {
        published = Map<String, dynamic>.from(r);
      }
    }
    // 준비·진행 화면이 이미 그 수양회의 조·숙소를 보여 주면 겹쳐 그리지 않는다.
    final inWindow =
        win != null &&
        (win.phase == RetreatPhase.prep || win.phase == RetreatPhase.live);
    if (published != null &&
        inWindow &&
        pick?['program_id'] == published['program_id']) {
      published = null;
    }
    if ((pick == null || win == null) && published == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pick != null && win != null) ...[
            // 오늘이 내 비행 날이면 그것이 맨 위다.
            TravelDayCard(programId: pick['program_id'] as String),
            if (win.phase == RetreatPhase.prep)
              _PrepView(
                programId: pick['program_id'] as String,
                name: (pick['program_name'] as String?) ?? '',
                win: win,
              ),
            if (win.phase == RetreatPhase.live)
              _LiveView(
                programId: pick['program_id'] as String,
                name: (pick['program_name'] as String?) ?? '',
                win: win,
              ),
          ],
          if (published != null)
            _PublishedView(
              programId: published['program_id'] as String,
              name: (published['program_name'] as String?) ?? '',
              row: published,
            ),
        ],
      ),
    );
  }
}

/// 내 방·내 조와 그 밑의 「변경을 요구합니다」. 담당자가 공개한 뒤에만
/// 그린다(091) — 서버도 공개 전에는 방·조를 보내지 않는다.
class _AssignmentBlock extends StatelessWidget {
  const _AssignmentBlock({required this.programId, required this.mine});

  final String programId;
  final Map<String, dynamic>? mine;

  @override
  Widget build(BuildContext context) {
    final m = mine;
    if (m == null || m['published'] != true) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        MyPeopleCard(mine: m),
        const SizedBox(height: 8),
        ChangeRequestSection(programId: programId),
      ],
    );
  }
}

/// 이틀 전보다 이른 수양회 — 이름·날짜·장소, 프로그램, 그리고 공개됐으면
/// 내 방·내 조(사용자 시안, 2026-12-30). 공개 전이면 방·조 자리에 "공개되면
/// 여기에 나온다" 고 적는다 — 빈자리로 두면 아예 없는 기능인 줄 안다.
class _PublishedView extends ConsumerWidget {
  const _PublishedView({
    required this.programId,
    required this.name,
    required this.row,
  });

  final String programId;
  final String name;

  /// GET /registrations/mine 의 한 줄(날짜·장소).
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = _locale(context);
    final mine = ref.watch(myAssignmentProvider(programId)).valueOrNull;
    final start = dayOf(row['start_date']);
    final end = dayOf(row['end_date']);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = [
      if (start != null) DateFormat.MMMEd(locale).format(start),
      if (end != null && end != start) DateFormat.MMMEd(locale).format(end),
    ].join(' – ');
    final place = '${row['location'] ?? ''}'.trim();
    final published = mine?['published'] == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _brandDeep,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (start != null && start.isAfter(today)) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2C14E),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.rtDday(start.difference(today).inDays),
                        style: const TextStyle(
                          color: _brandDeep,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (dates.isNotEmpty || place.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  [dates, place].where((x) => x.isNotEmpty).join(' · '),
                  style: const TextStyle(color: _onBrandMuted, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ScheduleDaysCard(programId: programId),
        if (published)
          _AssignmentBlock(programId: programId, mine: mine)
        else if (mine != null) ...[
          const SizedBox(height: 12),
          Text(
            l10n.rtAssignPending,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

// ─── 준비 화면 (D-2, D-1) ────────────────────────────────────
class _PrepView extends ConsumerWidget {
  const _PrepView({
    required this.programId,
    required this.name,
    required this.win,
  });

  final String programId;
  final String name;
  final RetreatWindow win;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mine = ref.watch(myAssignmentProvider(programId)).valueOrNull;
    final startText = DateFormat.MMMEd(_locale(context)).format(win.start);

    // 날짜만 있고 시각이 자정이면 "모름"이다(flight_moment.dart).
    // 비행 정보가 아예 없는 사람(현지 참가자)에게는 띄우지 않는다.
    final arrival = FlightMoment.parse(
      (mine?['arrival_flight'] as Map?)?['scheduled_arrival'],
    );
    final missingArrival = arrival.date != null && arrival.time == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _brand,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$name · ${l10n.rtStartsOn(startText)}',
                style: const TextStyle(color: _onBrandMuted, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    l10n.rtDday(win.days),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      l10n.rtSeeYou,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _InfoTiles(mine: mine),
            ],
          ),
        ),
        if (missingArrival) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _amberBg,
              border: Border.all(color: _amberLine),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.rtArrivalMissingTitle,
                  style: const TextStyle(
                    color: _amberStrong,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.rtArrivalMissingBody(
                    DateFormat.MMMd(_locale(context)).format(arrival.date!),
                  ),
                  style: const TextStyle(
                    color: _amberInk,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _amberStrong,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  onPressed: () => context.push('/registration/$programId'),
                  child: Text(l10n.rtArrivalFix),
                ),
              ],
            ),
          ),
        ],
        // 같은 방·같은 조에 누가 있는지(2026-12). 공개 뒤에만(091).
        _AssignmentBlock(programId: programId, mine: mine),
        // 날짜별 프로그램(2026-12-30 시안). 이틀 전 화면으로 넘어와도
        // 그 전에 보던 카드가 그대로 있어야 한다.
        const SizedBox(height: 12),
        ScheduleDaysCard(programId: programId),
        const SizedBox(height: 12),
        _Shortcuts(programId: programId, withTransport: true),
      ],
    );
  }
}

/// 방·조·봉사 세 칸. 아직 안 정해졌으면 "아직 전".
class _InfoTiles extends StatelessWidget {
  const _InfoTiles({required this.mine});

  final Map<String, dynamic>? mine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 방 칸에 층도 붙인다(2027-01) — 「302호 · 3층」.
    final roomMap = mine?['room'] as Map?;
    final floor = floorLabel(l10n, roomMap?['floor']);
    final roomName = roomMap?['name'] as String?;
    final room = roomName == null
        ? null
        : [roomName, floor].where((x) => x.isNotEmpty).join(' · ');
    final group = (mine?['group'] as Map?)?['name'] as String?;
    final services = ((mine?['services'] as List?) ?? const [])
        .whereType<Map>()
        .map((s) => serviceRoleLabel(l10n, Map<String, dynamic>.from(s)))
        .join(', ');

    Widget tile(String label, String? value) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: _brandTile,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: _onBrandMuted, fontSize: 11),
            ),
            Text(
              (value == null || value.isEmpty) ? l10n.rtNotYet : value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );

    return Row(
      children: [
        tile(l10n.rtRoom, room),
        const SizedBox(width: 8),
        tile(l10n.rtGroup, group),
        const SizedBox(width: 8),
        tile(l10n.rtService, services),
      ],
    );
  }
}

/// 일정 · 자료 · (준비 기간이면) 오는 길.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.programId, required this.withTransport});

  final String programId;
  final bool withTransport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget button(IconData icon, String label, String path) => Expanded(
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: _brandDeep,
          side: const BorderSide(color: _brand),
          minimumSize: const Size.fromHeight(44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        onPressed: () => context.push(path),
        icon: Icon(icon, size: 18),
        label: Text(label, overflow: TextOverflow.ellipsis),
      ),
    );
    return Row(
      children: [
        button(
          Icons.event_note_outlined,
          l10n.rtSchedule,
          '/program/$programId/schedule',
        ),
        const SizedBox(width: 8),
        button(
          Icons.picture_as_pdf_outlined,
          l10n.rtLibrary,
          '/program/$programId/library',
        ),
        if (withTransport) ...[
          const SizedBox(width: 8),
          button(
            Icons.directions_bus_outlined,
            l10n.rtGettingThere,
            '/program/$programId/my-transport',
          ),
        ],
      ],
    );
  }
}

// ─── 진행 중 홈 ──────────────────────────────────────────────
class _Item {
  _Item(this.title, this.description, this.at);

  final String title;
  final String description;
  final DateTime at;
}

class _LiveView extends ConsumerStatefulWidget {
  const _LiveView({
    required this.programId,
    required this.name,
    required this.win,
  });

  final String programId;
  final String name;
  final RetreatWindow win;

  @override
  ConsumerState<_LiveView> createState() => _LiveViewState();
}

class _LiveViewState extends ConsumerState<_LiveView> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // "N분 뒤 시작"이 멈춰 있지 않도록 1분마다 다시 그린다.
    _tick = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = _locale(context);
    final now = DateTime.now();
    final raw =
        ref.watch(retreatSchedulesProvider(widget.programId)).valueOrNull ??
        const [];
    final items = <_Item>[];
    for (final s in raw.whereType<Map>()) {
      final at = DateTime.tryParse('${s['scheduled_at'] ?? ''}')?.toLocal();
      if (at == null) continue;
      items.add(
        _Item('${s['title'] ?? ''}', '${s['description'] ?? ''}'.trim(), at),
      );
    }
    items.sort((a, b) => a.at.compareTo(b.at));

    final next = items.where((i) => i.at.isAfter(now)).firstOrNull;
    // 시작한 지 90분이 안 된 순서는 "지금 진행 중"으로 본다. 일정에는 끝나는
    // 시각이 없다.
    final current = items
        .where((i) => !i.at.isAfter(now) && now.difference(i.at).inMinutes < 90)
        .lastOrNull;
    final minutesToNext = next == null
        ? null
        : (next.at.difference(now).inSeconds / 60).ceil();
    final heroIsCurrent =
        current != null && (minutesToNext == null || minutesToNext > 60);
    final hero = heroIsCurrent ? current : next;
    final heroLabel = hero == null
        ? null
        : heroIsCurrent
        ? l10n.rtNow
        : (minutesToNext! <= 60
              ? l10n.rtInMinutes(minutesToNext)
              : l10n.rtNext);

    final today = items
        .where(
          (i) =>
              i.at.year == now.year &&
              i.at.month == now.month &&
              i.at.day == now.day,
        )
        .toList();
    final hm = DateFormat.Hm(locale);
    final dayText = DateFormat.MMMEd(locale).format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${widget.name} · ${l10n.rtDayOf(widget.win.days)} · $dayText',
          style: const TextStyle(color: _muted, fontSize: 12.5),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _brand,
            borderRadius: BorderRadius.circular(18),
          ),
          child: hero == null
              ? Text(
                  l10n.rtDoneToday,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        heroLabel!,
                        style: const TextStyle(
                          color: _brand,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hero.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hm.format(hero.at),
                      style: const TextStyle(
                        color: Color(0xFFE4E9F2),
                        fontSize: 14,
                      ),
                    ),
                    if (hero.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        hero.description,
                        style: const TextStyle(
                          color: _onBrandMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _InfoTiles(
                      mine: ref
                          .watch(myAssignmentProvider(widget.programId))
                          .valueOrNull,
                    ),
                  ],
                ),
        ),
        _AssignmentBlock(
          programId: widget.programId,
          mine: ref.watch(myAssignmentProvider(widget.programId)).valueOrNull,
        ),
        const SizedBox(height: 12),
        _Shortcuts(programId: widget.programId, withTransport: false),
        if (today.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.rtToday,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final i in today)
                    _TodayRow(
                      time: hm.format(i.at),
                      item: i,
                      past: !i.at.isAfter(now) && i != current,
                      isHero: i == hero,
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({
    required this.time,
    required this.item,
    required this.past,
    required this.isHero,
  });

  final String time;
  final _Item item;
  final bool past;
  final bool isHero;

  @override
  Widget build(BuildContext context) {
    final ink = past ? const Color(0xFF8A91A3) : const Color(0xFF1B2230);
    return Container(
      constraints: const BoxConstraints(minHeight: 42),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              time,
              style: TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: past ? FontWeight.w400 : FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            child: Text(
              item.title,
              style: TextStyle(
                color: isHero ? _brandDeep : ink,
                fontSize: 14,
                fontWeight: isHero ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (!past)
            const Icon(Icons.notifications_none, size: 16, color: _brand),
        ],
      ),
    );
  }
}
