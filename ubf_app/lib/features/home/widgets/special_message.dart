import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../../core/utils/api_client.dart';
import '../../assignment/providers/assignment_provider.dart';
import 'announcement_inbox.dart' show announcementText;

const _amber = Color(0xFFB35C00);
const _amberDeep = Color(0xFF8A4600);
const _amberInk = Color(0xFF6B4A2A);
const _paper = Color(0xFFFFF8EE);

/// 이번 실행에서 이미 띄운 특별 메시지. 닫기(X)를 누른 사람에게 홈을 다시
/// 그릴 때마다 같은 화면을 덮으면 앱을 쓸 수 없다 — 다음에 앱을 열 때 다시 뜬다.
final _shown = <String>{};

/// 홈이 공지를 받아 온 뒤 부른다. 확인하지 않은 특별 메시지(085)가 있으면
/// 가장 최근 것 하나를 화면 전체로 띄운다.
void maybeShowSpecialMessage(
  BuildContext context,
  List<Map<String, dynamic>> rows,
) {
  final open = rows.where(
    (a) =>
        a['is_special'] == true &&
        a['acked_at'] == null &&
        !_shown.contains('${a['id']}'),
  );
  final a = open.firstOrNull;
  if (a == null) return;
  _shown.add('${a['id']}');
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => SpecialMessageScreen(a: a),
      ),
    );
  });
}

/// 특별 메시지 — 화면 전체, "확인했습니다"를 눌러야 확인으로 잡힌다.
class SpecialMessageScreen extends ConsumerStatefulWidget {
  const SpecialMessageScreen({super.key, required this.a});

  final Map<String, dynamic> a;

  @override
  ConsumerState<SpecialMessageScreen> createState() =>
      _SpecialMessageScreenState();
}

class _SpecialMessageScreenState extends ConsumerState<SpecialMessageScreen> {
  bool _busy = false;

  Future<void> _ack() async {
    setState(() => _busy = true);
    try {
      await ApiClient.ackAnnouncement('${widget.a['id']}');
      ref.invalidate(myAnnouncementsProvider);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final a = widget.a;
    final title = announcementText(a, 'title', locale.languageCode);
    final body = announcementText(a, 'body', locale.languageCode);
    final when = DateTime.tryParse('${a['sent_at'] ?? ''}')?.toLocal();

    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _amberDeep,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: _amber,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.campaign,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.spHeader('${a['program_name'] ?? ''}'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _amberDeep,
                            ),
                          ),
                          if (when != null)
                            Text(
                              DateFormat.MMMd(
                                locale.toLanguageTag(),
                              ).add_Hm().format(when),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: _amberInk,
                              ),
                            ),
                          const SizedBox(height: 16),
                          if (title.isNotEmpty) ...[
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 24,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          SelectableText(
                            body,
                            style: TextStyle(
                              fontSize: title.isEmpty ? 20 : 16,
                              height: 1.65,
                              fontWeight: title.isEmpty
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: const Color(0xFF2B2F3A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _amber,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _busy ? null : _ack,
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.spGotIt),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.spGotItNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: _amberInk),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
