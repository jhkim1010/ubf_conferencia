import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mana/l10n/app_localizations.dart';

import '../../program/providers/program_provider.dart';
import '../../registration/widgets/my_registration_card.dart';
import '../../retreat/widgets/retreat_now_section.dart';
import '../widgets/announcement_inbox.dart';

/// 나의 첫 화면 — 관리자가 참석자로서 보는 홈(2027-01).
///
/// 관리자 홈에는 참석자 홈이 맨 아래에 끼워져 있고, 공동 관리자는 앱을 켜면
/// 대시보드로 곧장 넘어가서 자기 방·조를 찾기가 더 어렵다. 그래서 휴대폰의
/// 관리자 화면 맨 위 단추(MyHomeButton)로 이 화면을 연다.
///
/// **참석자 홈과 같은 조각을 쓴다.** 따로 그리면 참석자가 보는 것과 관리자가
/// 「내 것」으로 보는 것이 어긋난다.
class MyHomeScreen extends ConsumerWidget {
  const MyHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final rows = ref.watch(myRegistrationsProvider);
    final none = rows.hasValue && (rows.value ?? const []).isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myHomeTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myRegistrationsProvider.future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (rows.isLoading && !rows.hasValue)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (none)
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: Text(
                  l10n.myHomeEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[700], fontSize: 15),
                ),
              )
            else ...[
              // 수양회 카드 · 날짜별 프로그램 · 공개됐으면 내 방(층)·내 조.
              const RetreatNowSection(),
              const AnnouncementInbox(),
              const MyRegistrationsSection(),
            ],
          ],
        ),
      ),
    );
  }
}
