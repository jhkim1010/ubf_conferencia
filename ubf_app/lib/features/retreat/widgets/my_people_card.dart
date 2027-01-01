import 'package:flutter/material.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/study_language.dart';

// 내 방·내 조 (2026-12).
//
// 처음에는 방 번호와 조 번호(공부 언어)만 단추로 보인다. 단추를 두 번
// 누르면 그 아래에 같이 쓰는 사람·조원 이름이 펼쳐지고, 다시 두 번 누르면
// 접힌다(사용자 시안, 2026-12-30). 홈 맨 위에서 이름 수십 개가 늘 펼쳐져
// 있으면 정작 내 방·내 조가 어디인지가 묻힌다.
//
// 서버(GET /assignments/:programId/mine)가 나를 뺀 이름만 준다 — 연락처는
// 주지 않는다. 방도 조도 아직 없으면 그리지 않는다.

/// 방의 층(2027-01). 숫자만 적었으면 「3층」처럼 말로, 「PB」·「3층」처럼
/// 글자가 섞였으면 적은 그대로. 비었으면 ''.
String floorLabel(AppLocalizations l10n, Object? floor) {
  final f = floor == null ? '' : '$floor'.trim();
  if (f.isEmpty) return '';
  return RegExp(r'^\d+$').hasMatch(f) ? l10n.rtFloor(f) : f;
}

const _ink = Color(0xFF1E3257);
const _muted = Color(0xFF5A6275);
const _roomTint = Color(0xFFF5F6FA);
const _group = Color(0xFF8A5A00);
const _groupTint = Color(0xFFFBF6EC);

class MyPeopleCard extends StatefulWidget {
  const MyPeopleCard({super.key, required this.mine});

  /// GET /assignments/:programId/mine 의 응답.
  final Map<String, dynamic>? mine;

  @override
  State<MyPeopleCard> createState() => _MyPeopleCardState();
}

class _MyPeopleCardState extends State<MyPeopleCard> {
  bool _roomOpen = false;
  bool _groupOpen = false;

  static List<String> _names(Object? v) => [
    for (final x in (v as List?) ?? const [])
      if (x is String && x.trim().isNotEmpty) x.trim(),
  ];

  static String _text(Object? v) => v == null ? '' : '$v'.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final room = widget.mine?['room'] as Map?;
    final group = widget.mine?['group'] as Map?;
    if (room == null && group == null) return const SizedBox.shrink();

    final lang = studyLanguageLabel(group?['language'] as String?);
    // 숙소 위치 — 방 단추에 층을 붙인다. 분반 장소는 단추 밑에 한 줄로.
    final floor = floorLabel(l10n, room?['floor']);
    final place = _text(group?['location']);
    final buttons = <Widget>[
      if (room != null)
        Expanded(
          child: _TwiceButton(
            icon: Icons.bed_outlined,
            label: _text(room['name']),
            extra: floor.isEmpty ? null : '($floor)',
            color: _ink,
            open: _roomOpen,
            semantics: '${l10n.rtRoom} ${_text(room['name'])} $floor'.trim(),
            onToggle: () => setState(() => _roomOpen = !_roomOpen),
          ),
        ),
      if (group != null)
        Expanded(
          child: _TwiceButton(
            icon: Icons.menu_book_outlined,
            label: _text(group['name']),
            extra: lang.isEmpty ? null : '($lang)',
            color: _group,
            open: _groupOpen,
            semantics: '${l10n.rtGroup} ${_text(group['name'])} $lang'.trim(),
            onToggle: () => setState(() => _groupOpen = !_groupOpen),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              buttons[i],
            ],
          ],
        ),
        if (group != null && place.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.place_outlined, size: 16, color: _group),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  l10n.rtGroupMeetsAt(place),
                  style: const TextStyle(
                    color: _group,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 6),
        Text(
          l10n.rtTapTwiceHint,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted, fontSize: 12),
        ),
        if (room != null && _roomOpen) ...[
          const SizedBox(height: 10),
          _Names(
            title: '${_text(room['name'])} · ${l10n.rtRoommates}',
            names: _names(room['roommates']),
            empty: l10n.rtRoomAlone,
            tint: _roomTint,
            border: const Color(0xFFC9D3EA),
          ),
        ],
        if (group != null && _groupOpen) ...[
          const SizedBox(height: 10),
          _Names(
            title: '${_text(group['name'])} · ${l10n.rtGroupMembers}',
            names: _names(group['members']),
            empty: l10n.rtGroupAlone,
            tint: _groupTint,
            border: const Color(0xFFEBD9B4),
          ),
        ],
      ],
    );
  }
}

/// 두 번 눌러 펼치는 단추.
///
/// 화면 읽기(TalkBack·VoiceOver)에서는 "두 번 탭" 이 곧 누르기라서, 그
/// 길로는 한 번 누르기로 열고 닫는다 — 두 번 누르기를 따로 요구하면
/// 화면 읽기를 쓰는 분은 명단을 영영 못 연다.
class _TwiceButton extends StatelessWidget {
  const _TwiceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.open,
    required this.semantics,
    required this.onToggle,
    this.extra,
  });

  final IconData icon;
  final String label;
  final String? extra;
  final Color color;
  final bool open;
  final String semantics;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final fg = open ? Colors.white : color;
    return Semantics(
      button: true,
      expanded: open,
      label: semantics,
      onTap: onToggle,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: onToggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: open ? color : Colors.white,
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F1E3257),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: 8),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: label,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (extra != null)
                        TextSpan(
                          text: ' $extra',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 펼친 명단 — 두 줄로 이름을 늘어놓는다.
class _Names extends StatelessWidget {
  const _Names({
    required this.title,
    required this.names,
    required this.empty,
    required this.tint,
    required this.border,
  });

  final String title;
  final List<String> names;
  final String empty;
  final Color tint;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (names.isEmpty)
            Text(empty, style: const TextStyle(color: _muted, fontSize: 13.5))
          else
            LayoutBuilder(
              builder: (context, box) {
                final w = (box.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    for (final n in names)
                      Container(
                        width: w,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: tint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          n,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _ink, fontSize: 14),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
