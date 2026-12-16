import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mana/l10n/app_localizations.dart';
import '../../../core/utils/api_client.dart';
import '../../assignment/providers/assignment_provider.dart';
import '../../../core/utils/service_role_label.dart';
import '../../../core/constants/world_countries.dart';

// 공지 보내기 (044)
//
// 알림을 보낼 길이 일정 알림(자동)과 봉사 도움 요청(043)뿐이었다.
// "302호 물이 안 나옵니다", "3조는 강당 앞으로" 같은 말은 전할 데가 없어
// 단톡방으로 나가고, 앱에만 등록하고 단톡방에 없는 사람에게는 닿지 않는다.
//
// 받는 사람을 좁힐 수 있어야 한다 — 전체에게만 보낼 수 있으면, 한 방에
// 할 말도 전원을 울리게 된다.
//
// 2026-12 다시 짰다. 넓은 화면은 왼쪽 쓰기 · 오른쪽 보낸 공지로 나누고,
// 보내기 전에 몇 명에게 가는지(앱 알림 몇 명인지) 보여 준다. 방·조는
// 대화상자 대신 바로 아래에 펼쳐 인원과 함께 고른다.

const _ink = Color(0xFF1B2230);
const _muted = Color(0xFF5A6275);
const _line = Color(0xFFE3E6EE);
const _brand = Color(0xFF2F4A7A);
const _brandSoft = Color(0xFFEAF0FA);
// 특별 메시지(085)
const _amber = Color(0xFFB35C00);
const _amberSoft = Color(0xFFFFF4E5);
const _amberLine = Color(0xFFF3C98B);

/// 대상 하나 — 방 하나, 조 하나, 나라 하나, 봉사팀 하나.
class _Target {
  final String id;
  final String label;
  final int people;
  final int push;
  const _Target(this.id, this.label, this.people, this.push);
}

class AnnounceScreen extends ConsumerStatefulWidget {
  final String programId;

  const AnnounceScreen({super.key, required this.programId});

  @override
  ConsumerState<AnnounceScreen> createState() => _AnnounceScreenState();
}

class _AnnounceScreenState extends ConsumerState<AnnounceScreen> {
  final _bodyCtrl = TextEditingController();
  String _kind = 'all';
  String? _targetId;
  bool _busy = false;

  /// 특별 메시지(085) — 화면 전체로 띄우고 확인을 받는다.
  bool _special = false;

  @override
  void dispose() {
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: error ? Colors.red : null),
    );
  }

  static bool _needsTarget(String kind) =>
      kind == 'room' ||
      kind == 'group' ||
      kind == 'country' ||
      kind == 'service';

  String _kindLabel(AppLocalizations l10n, String kind) => switch (kind) {
    'room' => l10n.annToRoom,
    'group' => l10n.annToGroup,
    'country' => l10n.annToCountry,
    'unsubmitted' => l10n.annToUnsub,
    'unpaid' => l10n.annToUnpaid,
    'service' => l10n.annToService,
    _ => l10n.annToAll,
  };

  String _prompt(AppLocalizations l10n, String kind) => switch (kind) {
    'room' => l10n.annPickRoom,
    'group' => l10n.annPickGroup,
    'country' => l10n.annPickCountry,
    _ => l10n.annPickService,
  };

  static int _n(Object? v) => v is num ? v.toInt() : 0;

  /// 고를 수 있는 대상과 그 인원. 숫자는 서버가 보낼 때와 같은 규칙으로
  /// 센 것이다. 봉사팀은 아무도 없는 역할도 남긴다 — 지금 아무도 없다는
  /// 것도 보여 줘야 한다.
  List<_Target> _targets(
    AppLocalizations l10n,
    String kind,
    Map<String, dynamic> aud,
    List<Map<String, dynamic>> roles,
  ) {
    final rows = ((aud[kind] as List?) ?? const []).cast<Map>();
    if (kind == 'service') {
      final byKey = {for (final r in rows) '${r['id']}': r};
      return [
        for (final role in roles)
          _Target(
            '${role['key']}',
            serviceRoleLabel(l10n, role),
            _n(byKey['${role['key']}']?['people']),
            _n(byKey['${role['key']}']?['push']),
          ),
      ];
    }
    return [
      for (final r in rows)
        _Target(
          '${r['id']}',
          kind == 'country'
              ? (WorldCountries.display('${r['id']}') ?? '${r['id']}')
              : '${r['label'] ?? ''}',
          _n(r['people']),
          _n(r['push']),
        ),
    ];
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final r = await ApiClient.sendAnnouncement(
        widget.programId,
        body: _bodyCtrl.text.trim(),
        audienceKind: _kind,
        audienceId: _targetId,
        special: _special,
      );
      _bodyCtrl.clear();
      _special = false;
      ref.invalidate(announcementsProvider(widget.programId));
      _snack(l10n.annSent(((r['recipients'] ?? 0) as num).toInt()));
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final aud =
        ref
            .watch(announcementAudiencesProvider(widget.programId))
            .valueOrNull ??
        const <String, dynamic>{};
    final roles =
        ((ref
                        .watch(serviceBoardProvider(widget.programId))
                        .valueOrNull?['roles']
                    as List?) ??
                const [])
            .cast<Map<String, dynamic>>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.annTitle),
            Text(
              l10n.annSubtitle,
              style: const TextStyle(fontSize: 12.5, color: _muted),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, box) {
          final compose = _compose(context, l10n, aud, roles);
          final past = _past(context, l10n, aud, roles);
          // 넓으면 나란히 — 쓰면서 지난 공지를 본다. 좁으면 쌓는다.
          if (box.maxWidth < 900) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              children: [compose, const SizedBox(height: 20), past],
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 12, 24),
                      child: compose,
                    ),
                  ),
                  // 옆 패널은 예전 폭의 2/3 로 줄였다(2026-12).
                  SizedBox(
                    width: box.maxWidth < 1200 ? 240 : 268,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 24, 24, 24),
                      child: past,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _step(int n, String title) => Row(
    children: [
      CircleAvatar(
        radius: 12,
        backgroundColor: _brand,
        child: Text(
          '$n',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ],
  );

  Widget _kindGroup(AppLocalizations l10n, String title, List<String> kinds) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: _muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final k in kinds)
                ChoiceChip(
                  label: Text(_kindLabel(l10n, k)),
                  selected: _kind == k,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _kind = k;
                    _targetId = null;
                  }),
                ),
            ],
          ),
        ],
      );

  Widget _compose(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> aud,
    List<Map<String, dynamic>> roles,
  ) {
    final needs = _needsTarget(_kind);
    final targets = needs
        ? _targets(l10n, _kind, aud, roles)
        : const <_Target>[];
    final picked = targets.where((t) => t.id == _targetId).firstOrNull;

    // 몇 명에게 가는가. 대상을 아직 안 골랐으면 셀 것이 없다.
    final int? people;
    final int push;
    if (needs) {
      people = picked?.people;
      push = picked?.push ?? 0;
    } else {
      final m = aud[_kind] as Map?;
      people = m == null ? null : _n(m['people']);
      push = _n(m?['push']);
    }
    final who = picked == null
        ? _kindLabel(l10n, _kind)
        : '${_kindLabel(l10n, _kind)} · ${picked.label}';
    final body = _bodyCtrl.text.trim();
    final ready =
        !_busy &&
        body.isNotEmpty &&
        (people ?? 0) > 0 &&
        (!needs || picked != null);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _step(1, l10n.annStepWho),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                _kindGroup(l10n, l10n.annGroupEveryone, const ['all']),
                _kindGroup(l10n, l10n.annGroupPick, const [
                  'room',
                  'group',
                  'country',
                  'service',
                ]),
                _kindGroup(l10n, l10n.annGroupTodo, const [
                  'unsubmitted',
                  'unpaid',
                ]),
              ],
            ),
            if (needs) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _prompt(l10n, _kind),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (targets.isEmpty)
                      Text(
                        l10n.tblEmpty,
                        style: const TextStyle(fontSize: 12.5, color: _muted),
                      )
                    else
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final t in targets)
                            ChoiceChip(
                              showCheckmark: false,
                              selected: t.id == _targetId,
                              label: Text(
                                '${t.label}  ${l10n.unitPeople(t.people)}',
                              ),
                              onSelected: (_) =>
                                  setState(() => _targetId = t.id),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            _reach(l10n, needs && picked == null, who, people, push),
            const SizedBox(height: 24),
            _step(2, l10n.annStepWhat),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyCtrl,
              minLines: 4,
              maxLines: 8,
              maxLength: 1000,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.annBody,
                alignLabelWithHint: true,
                helperText: l10n.annAutoTranslate,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.annPreviewTitle,
              style: const TextStyle(
                fontSize: 12.5,
                color: _muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _preview(l10n, body),
            const SizedBox(height: 8),
            Text(
              l10n.annWhere,
              style: const TextStyle(fontSize: 12, color: _muted),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: _special ? _amberSoft : null,
                border: Border.all(color: _special ? _amberLine : _line),
                borderRadius: BorderRadius.circular(12),
              ),
              child: CheckboxListTile(
                value: _special,
                onChanged: (v) => setState(() => _special = v ?? false),
                activeColor: _amber,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  l10n.annSpecialToggle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.annSpecialHint,
                  style: const TextStyle(fontSize: 12.5, color: _muted),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _special ? _amber : _brand,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: ready ? _send : null,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send, size: 18),
                label: Text(
                  (people ?? 0) > 0 ? l10n.annSendTo(people!) : l10n.annSend,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "방 · 302호 · 4명에게 갑니다". 0명이면 보내기 전에 그것을 말한다 —
  /// 보내고 나서 서버의 "받을 사람이 없습니다" 를 만나는 것보다 낫다.
  Widget _reach(
    AppLocalizations l10n,
    bool pickFirst,
    String who,
    int? people,
    int push,
  ) {
    final empty = !pickFirst && people == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: empty ? const Color(0xFFFFF4E5) : _brandSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            empty ? Icons.warning_amber_rounded : Icons.groups_outlined,
            size: 20,
            color: empty ? const Color(0xFFB35C00) : _brand,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: pickFirst
                ? Text(
                    l10n.annPickFirst,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  )
                : empty
                ? Text(
                    l10n.annNobody,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8A4600),
                    ),
                  )
                : people == null
                ? const LinearProgressIndicator()
                : Wrap(
                    spacing: 12,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.annWillReach(who, people),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E3257),
                        ),
                      ),
                      Text(
                        l10n.annPushNote(push),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF3A4256),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// 받는 사람 폰에 뜨는 알림 모양.
  Widget _preview(AppLocalizations l10n, String body) => Align(
    alignment: Alignment.centerLeft,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _ink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _brand,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.campaign, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.annPreviewFrom,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFAEB6C8),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body.isEmpty ? l10n.annPreviewEmpty : body,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: body.isEmpty
                          ? const Color(0xFFAEB6C8)
                          : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// 지난 공지의 대상 이름. 방·조는 id 만 남아 있으므로 지금 목록에서
  /// 이름을 찾는다. 지워진 방이면 갈래 이름만 붙인다.
  String _pastTo(
    AppLocalizations l10n,
    Map<String, dynamic> a,
    Map<String, dynamic> aud,
    List<Map<String, dynamic>> roles,
  ) {
    final kind = '${a['audience_kind'] ?? 'all'}';
    final id = a['audience_id'];
    final base = _kindLabel(l10n, kind);
    if (id == null || !_needsTarget(kind)) return base;
    final t = _targets(
      l10n,
      kind,
      aud,
      roles,
    ).where((t) => t.id == '$id').firstOrNull;
    final name =
        t?.label ??
        (kind == 'country' ? (WorldCountries.display('$id') ?? '$id') : '');
    return name.isEmpty ? base : '$base · $name';
  }

  Widget _past(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> aud,
    List<Map<String, dynamic>> roles,
  ) {
    final past = ref.watch(announcementsProvider(widget.programId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.annPast,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        past.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(l10n.commonErrorDetail('$e')),
          data: (rows) {
            if (rows.isEmpty) {
              return Text(
                l10n.annNoneYet,
                style: const TextStyle(fontSize: 13, color: _muted),
              );
            }
            return Column(
              children: [
                for (final a in rows.cast<Map<String, dynamic>>())
                  _pastCard(l10n, a, _pastTo(l10n, a, aud, roles)),
              ],
            );
          },
        ),
      ],
    );
  }

  /// 특별 메시지를 아직 확인하지 않은 사람 — 찾아가 말할 수 있게 방까지.
  Future<void> _showUnacked(AppLocalizations l10n, String id) async {
    List<dynamic> rows;
    try {
      rows = await ApiClient.getUnackedAnnouncement(widget.programId, id);
    } on ApiException catch (e) {
      _snack(e.message, error: true);
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.annUnackedTitle),
        content: SizedBox(
          width: 360,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final r in rows.whereType<Map>())
                ListTile(
                  dense: true,
                  title: Text('${r['name'] ?? ''}'),
                  subtitle: Text(
                    [
                      if (r['room'] != null) '${r['room']}',
                      if (r['country'] != null)
                        WorldCountries.display('${r['country']}') ??
                            '${r['country']}',
                    ].join(' · '),
                  ),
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

  Widget _pastCard(AppLocalizations l10n, Map<String, dynamic> a, String to) {
    // 보낼 당시 몇 명에게 갔는지(083). 지금 다시 세면 사람이 바뀌어 있다.
    final total = _n(a['recipients']);
    final special = a['is_special'] == true;
    // 특별 메시지는 읽음이 아니라 "확인했습니다"를 센다(085).
    final read = special ? _n(a['ack_count']) : _n(a['read_count']);
    final pushed = _n(a['pushed']);
    // 어느 언어로 나갔는지(070). 번역기를 안 붙였거나 실패하면 원문
    // 하나뿐이고, 그것도 밝힌다 — 나갔다고만 적어 두면 담당자는 네 언어로
    // 갔다고 믿는다.
    final m = a['body_i18n'] as Map?;
    final langs = m == null
        ? const <String>[]
        : (m.keys.map((k) => '$k').toList()..sort());
    final when = '${a['sent_at'] ?? ''}'.replaceAll('T', ' ').split('.')[0];
    final done = total > 0 && read >= total;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _brandSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    to,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E3257),
                    ),
                  ),
                ),
              ),
              if (special) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _amber,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.annSpecialBadge,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              const Spacer(),
              Text(when, style: const TextStyle(fontSize: 12, color: _muted)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${a['body'] ?? ''}',
            style: const TextStyle(fontSize: 14, height: 1.55, color: _ink),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : read / total,
              minHeight: 6,
              backgroundColor: _line,
              color: done ? const Color(0xFF2E7D4F) : _brand,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 2,
            children: [
              Text(
                special
                    ? l10n.annAckOf(read, total)
                    : l10n.annReadOf(read, total),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              if (pushed > 0)
                Text(
                  l10n.annPushed(pushed),
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              Text(
                langs.length > 1
                    ? l10n.annTranslated(langs.join(' '))
                    : l10n.annNotTranslated,
                style: TextStyle(
                  fontSize: 12,
                  color: langs.length > 1 ? _muted : const Color(0xFF8A4600),
                ),
              ),
            ],
          ),
          if (special && read < total)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: _brand,
                ),
                onPressed: () => _showUnacked(l10n, '${a['id']}'),
                child: Text(l10n.annShowUnacked(total - read)),
              ),
            ),
        ],
      ),
    );
  }
}
