import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mana/l10n/app_localizations.dart';

/// 「나의 첫 화면 보기」 — 휴대폰의 관리자 화면 맨 위(2027-01).
///
/// 관리자도 참석자다. 수양회 당일 휴대폰으로 「내 방이 몇 층이지」를 볼 때
/// 관리 메뉴를 헤치고 내려가지 않게 한다. 관리자 화면은 그대로 두고 단추만
/// 얹는다.
///
/// 휴대폰에서만 보인다(짧은 변 600 미만). 컴퓨터·태블릿의 관리자 화면은
/// 바꾸지 않는다 — 그 화면은 일하는 자리다.
class MyHomeButton extends StatelessWidget {
  const MyHomeButton({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  static bool shows(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide < 600;

  @override
  Widget build(BuildContext context) {
    if (!shows(context)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => context.push('/my-home'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.home_outlined, color: scheme.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.myHomeButton,
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.myHomeButtonSub,
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
