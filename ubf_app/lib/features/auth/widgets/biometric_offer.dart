import 'package:flutter/material.dart';

import '../../../core/utils/api_client.dart';
import '../../../core/utils/biometric_login.dart';
import '../../../l10n/app_localizations.dart';

// 지문·얼굴로 로그인을 켜고 끄는 곳(2026-12-31). 홈 화면이 쓴다.

/// 로그인 뒤 한 번 묻는다. 쓸 수 없는 기기, 이미 켠 기기, 「나중에」를
/// 누른 기기에는 묻지 않는다.
Future<void> offerBiometricOnce(BuildContext context) async {
  if (!await BiometricLogin.available()) return;
  if (await BiometricLogin.isEnabled()) return;
  if (await BiometricLogin.offerDeclined()) return;
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.fingerprint, size: 36),
      title: Text(l10n.bioOfferTitle),
      content: Text(l10n.bioOfferBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.bioOfferLater),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.bioOfferEnable),
        ),
      ],
    ),
  );
  if (yes != true) {
    // 바깥을 눌러 닫은 것도 「나중에」다. 메뉴에서 언제든 켤 수 있다.
    await BiometricLogin.declineOffer();
    return;
  }
  if (context.mounted) await _enable(context);
}

/// 홈 메뉴에서 켜거나 끈다.
Future<void> toggleBiometric(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  if (await BiometricLogin.isEnabled()) {
    await BiometricLogin.disable();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bioDisabled)));
    }
    return;
  }
  if (context.mounted) await _enable(context);
}

Future<void> _enable(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final ok = await BiometricLogin.enable(
      reason: l10n.bioReasonEnable,
      title: l10n.bioPromptTitle,
      cancel: l10n.actionCancel,
    );
    if (ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bioEnabled)));
    }
  } on ApiException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    }
  }
}
