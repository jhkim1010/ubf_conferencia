import 'package:flutter/material.dart';
import 'package:mana/l10n/app_localizations.dart';

// 내 방·내 조에서 함께하는 사람 (2026-12).
//
// 준비 화면·진행 중 홈의 "내 방 / 내 조" 칸은 이름만 보였다. 참가자가 다시
// 로그인했을 때 알고 싶은 것은 그 방을 누구와 쓰는지, 그 조에 누가 있는지다.
// 서버(GET /assignments/:programId/mine)가 나를 뺀 이름만 준다 — 연락처는
// 주지 않는다.
//
// 방도 조도 아직 없으면 그리지 않는다. 위의 칸이 이미 "아직 전" 이라고 말한다.

const _ink = Color(0xFF1E3257);
const _muted = Color(0xFF5A6275);
const _line = Color(0xFFEEF0F5);

class MyPeopleCard extends StatelessWidget {
  const MyPeopleCard({super.key, required this.mine});

  /// GET /assignments/:programId/mine 의 응답.
  final Map<String, dynamic>? mine;

  static List<String> _names(Object? v) => [
    for (final x in (v as List?) ?? const [])
      if (x is String && x.trim().isNotEmpty) x.trim(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final room = mine?['room'] as Map?;
    final group = mine?['group'] as Map?;
    if (room == null && group == null) return const SizedBox.shrink();

    String text(Object? v) => v == null ? '' : '$v'.trim();

    final sections = <Widget>[];
    if (room != null) {
      final floor = text(room['floor']);
      final roommates = _names(room['roommates']);
      sections.add(
        _Section(
          title: [
            '${l10n.rtRoom} · ${text(room['name'])}',
            if (floor.isNotEmpty) l10n.rtRoomFloor(floor),
          ].join(' · '),
          label: l10n.rtRoommates,
          names: roommates,
          empty: l10n.rtRoomAlone,
        ),
      );
    }
    if (group != null) {
      final details = [
        if (text(group['leader']).isNotEmpty)
          '${l10n.rtGroupLeader}: ${text(group['leader'])}',
        if (text(group['location']).isNotEmpty)
          '${l10n.rtGroupPlace}: ${text(group['location'])}',
      ];
      sections.add(
        _Section(
          title: '${l10n.rtGroup} · ${text(group['name'])}',
          subtitle: details.join(' · '),
          label: l10n.rtGroupMembers,
          names: _names(group['members']),
          empty: l10n.rtGroupAlone,
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < sections.length; i++) ...[
              if (i > 0) const Divider(height: 22, color: _line),
              sections[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.label,
    required this.names,
    required this.empty,
    this.subtitle = '',
  });

  final String title;
  final String subtitle;
  final String label;
  final List<String> names;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12.5)),
        ],
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 4),
        if (names.isEmpty)
          Text(empty, style: const TextStyle(color: _muted, fontSize: 13.5))
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final n in names)
                Chip(
                  label: Text(n, style: const TextStyle(fontSize: 13)),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
            ],
          ),
      ],
    );
  }
}
