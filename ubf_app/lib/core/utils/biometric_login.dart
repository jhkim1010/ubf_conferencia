import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import 'api_client.dart';

/// 지문·얼굴로 로그인(2026-12-31).
///
/// 로그인 표(JWT)는 24시간이면 끝난다. 켜 두면 서버가 이 기기 전용 열쇠를
/// 주고(093), 기기는 그것을 보안 저장소에 둔다. 지문이나 얼굴을 확인한
/// 뒤에만 꺼내 새 로그인 표와 바꾼다. 쓸 때마다 서버가 새 열쇠를 준다.
///
/// 휴대폰·태블릿(안드로이드·iOS)에서만 쓴다. 웹·데스크톱은 늘 꺼져 있다.
class BiometricLogin {
  static const _storage = FlutterSecureStorage();
  static const _kKeyId = 'device_key_id';
  static const _kSecret = 'device_key_secret';
  // 「나중에」를 누른 기기에는 다시 묻지 않는다 — 메뉴에서 켤 수 있다.
  static const _kOfferDeclined = 'device_key_offer_declined';

  static final _auth = LocalAuthentication();

  static bool get platformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// 이 기기에 지문이나 얼굴이 등록돼 있어 쓸 수 있는지.
  static Future<bool> available() async {
    if (!platformSupported) return false;
    try {
      if (!await _auth.isDeviceSupported()) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// 이 기기에 열쇠가 있는지(= 켜져 있는지).
  static Future<bool> isEnabled() async {
    if (!platformSupported) return false;
    try {
      return await _storage.read(key: _kKeyId) != null;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> offerDeclined() async =>
      await _storage.read(key: _kOfferDeclined) == '1';

  static Future<void> declineOffer() =>
      _storage.write(key: _kOfferDeclined, value: '1');

  /// 지문·얼굴을 확인한다. 취소·실패·잠김은 모두 false.
  static Future<bool> _confirm(
    String reason, {
    required String title,
    required String cancel,
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
        // 안드로이드 창은 기본이 영어라 앱 언어로 넘긴다. iOS 는 기기가
        // 알아서 옮긴다.
        authMessages: [
          AndroidAuthMessages(signInTitle: title, cancelButton: cancel),
        ],
      );
    } on LocalAuthException catch (e) {
      debugPrint('[BIO] 확인 실패: ${e.code}');
      return false;
    } catch (e) {
      debugPrint('[BIO] 확인 실패: $e');
      return false;
    }
  }

  /// 켠다 — 로그인한 상태에서. 지문·얼굴을 한 번 확인하고 열쇠를 받는다.
  static Future<bool> enable({
    required String reason,
    required String title,
    required String cancel,
  }) async {
    if (!await _confirm(reason, title: title, cancel: cancel)) return false;
    final data = await ApiClient.enrollDeviceKey(_deviceName);
    await _storage.write(key: _kKeyId, value: data['keyId'] as String);
    await _storage.write(key: _kSecret, value: data['secret'] as String);
    return true;
  }

  /// 지문·얼굴로 로그인한다. 확인을 안 했거나 취소하면 false.
  ///
  /// 서버가 열쇠를 거절하면(끝났거나 지워졌거나) 이 기기의 열쇠도 지우고
  /// [ApiException] 을 그대로 올린다 — 그 뒤로는 단추가 사라진다.
  static Future<bool> signIn({
    required String reason,
    required String title,
    required String cancel,
  }) async {
    final keyId = await _storage.read(key: _kKeyId);
    final secret = await _storage.read(key: _kSecret);
    if (keyId == null || secret == null) return false;
    if (!await _confirm(reason, title: title, cancel: cancel)) return false;
    try {
      final next = await ApiClient.loginWithDeviceKey(keyId, secret);
      await _storage.write(key: _kSecret, value: next);
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401) await _forget();
      rethrow;
    }
  }

  /// 끈다 — 로그아웃할 때도. 서버에서 못 지워도 이 기기에서는 지운다.
  static Future<void> disable() async {
    if (!platformSupported) return;
    try {
      final keyId = await _storage.read(key: _kKeyId);
      final secret = await _storage.read(key: _kSecret);
      if (keyId != null && secret != null) {
        await ApiClient.revokeDeviceKey(keyId, secret);
      }
    } catch (e) {
      debugPrint('[BIO] 서버 열쇠 삭제 실패: $e');
    }
    await _forget();
  }

  static Future<void> _forget() async {
    await _storage.delete(key: _kKeyId);
    await _storage.delete(key: _kSecret);
  }

  // 사람이 알아보라고 서버에 적어 두는 이름. 기기 정보 플러그인을 들이지
  // 않으려고 플랫폼만 적는다.
  static String get _deviceName =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'iOS' : 'Android';
}
