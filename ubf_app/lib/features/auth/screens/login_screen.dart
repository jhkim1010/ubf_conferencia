import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../providers/auth_provider.dart';
import '../../../core/utils/api_client.dart';
import '../../../core/utils/biometric_login.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/widgets/language_picker.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoading = false;
  int _logoTapCount = 0;
  bool _showDevLogin = false;

  // 이 기기에 지문·얼굴 열쇠가 있으면 단추를 보이고, 화면이 처음 뜰 때 한 번
  // 바로 묻는다(2026-12-31). 로그인 표가 끝나 이 화면으로 온 사람이 단추를
  // 찾지 않아도 되게.
  bool _bioEnabled = false;

  @override
  void initState() {
    super.initState();
    BiometricLogin.isEnabled().then((on) {
      if (!mounted || !on) return;
      setState(() => _bioEnabled = true);
      _signInWithBiometric();
    });
  }

  Future<void> _signInWithBiometric() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      await ref
          .read(authProvider.notifier)
          .signInWithBiometric(
            reason: l10n.bioReasonSignIn,
            title: l10n.bioPromptTitle,
            cancel: l10n.actionCancel,
          );
    } on ApiException catch (e) {
      debugPrint('[AUTH] 지문·얼굴 오류: $e');
      // 401 이면 열쇠가 지워졌다 — 단추도 거둔다.
      final still = await BiometricLogin.isEnabled();
      if (mounted) {
        setState(() => _bioEnabled = still);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.bioFailed)));
      }
    } catch (e) {
      debugPrint('[AUTH] 지문·얼굴 오류: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.bioFailed)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).signInWithGoogle();
    } catch (e, st) {
      debugPrint('[AUTH] 구글 오류: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.authGoogleFailed('$e')),
            duration: const Duration(seconds: 10),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 아이폰에서만 보인다(애플 심사 지침 4.8). 맥·안드로이드·웹은 구글만.
  static bool get _showApple =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _signInWithApple() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).signInWithApple();
    } catch (e, st) {
      debugPrint('[AUTH] 애플 오류: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.authAppleFailed('$e')),
            duration: const Duration(seconds: 10),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInDev() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).signInDev();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.authDevFailed('$e')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        // 화면이 낮으면 스크롤된다.
        //
        // 예전에는 Column 하나뿐이라 폰을 가로로 눕히면 내용이 화면보다
        // 길어지는데 움직일 수가 없었다 — 로그인 단추가 화면 밖으로 나가
        // 들어올 길이 막혔다. 세로에서는 지금 그대로 가운데에 놓인다:
        // 높이가 남으면 minHeight 가 화면을 채우고 Spacer 가 살아 있다.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      // 로그인 전에도 언어를 바꿀 수 있어야 한다 — 읽을 수 없는 언어로
                      // 이 화면이 떠 있으면 진입 자체가 막힌다.
                      const Align(
                        alignment: Alignment.centerRight,
                        child: LanguageButton(),
                      ),
                      const Spacer(flex: 2),
                      // 로고 영역 (5번 탭하면 테스트 로그인 표시)
                      GestureDetector(
                        onTap: () {
                          final next = _logoTapCount + 1;
                          if (next >= 5) {
                            setState(() {
                              _logoTapCount = 0;
                              _showDevLogin = true;
                            });
                          } else {
                            setState(() => _logoTapCount = next);
                          }
                        },
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.church,
                            color: Colors.white,
                            size: 60,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Mana',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.appTagline,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const Spacer(flex: 2),
                      // 지문·얼굴로 로그인 — 켜 둔 기기에서만.
                      if (_bioEnabled && !_isLoading) ...[
                        FilledButton.icon(
                          onPressed: _signInWithBiometric,
                          icon: const Icon(Icons.fingerprint, size: 26),
                          label: Text(
                            l10n.bioSignIn,
                            style: const TextStyle(fontSize: 16),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // 구글 로그인 버튼
                      _isLoading
                          ? const CircularProgressIndicator()
                          : OutlinedButton.icon(
                              onPressed: _signInWithGoogle,
                              icon: Image.network(
                                'https://www.google.com/favicon.ico',
                                width: 24,
                                height: 24,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.login),
                              ),
                              label: Text(
                                l10n.authSignInGoogle,
                                style: const TextStyle(fontSize: 16),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                      // 애플은 자기 단추 모양을 쓰라고 한다(HIG).
                      if (_showApple && !_isLoading) ...[
                        const SizedBox(height: 12),
                        SignInWithAppleButton(
                          onPressed: _signInWithApple,
                          text: l10n.authSignInApple,
                          height: 56,
                          style: SignInWithAppleButtonStyle.black,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                        ),
                      ],
                      if (_showDevLogin) ...[
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 4),
                        OutlinedButton.icon(
                          onPressed: _isLoading ? null : _signInDev,
                          icon: const Icon(Icons.developer_mode, size: 18),
                          label: Text(l10n.authSignInDev),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            foregroundColor: Colors.grey[600],
                            side: BorderSide(color: Colors.grey[300]!),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        l10n.authTermsNotice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
