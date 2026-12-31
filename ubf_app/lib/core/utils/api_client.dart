import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

// JWT + HTTP 기반 API 클라이언트
// 모든 요청에 Authorization: Bearer {token} 헤더 자동 추가
// macOS: keychain 엔타이틀먼트 불필요한 SharedPreferences 사용
// iOS/Android: 보안 키체인인 FlutterSecureStorage 사용
class ApiClient {
  /// "본문에 넣지 않는다" 를 나타내는 표식. null 은 "지운다" 라는 뜻이라
  /// 둘을 구별해야 한다.
  static const _unset = Object();

  static const _storage = FlutterSecureStorage();
  static String? _cachedToken;

  // ─── 토큰 관리 ────────────────────────────────────────────

  static Future<String?> getToken() async {
    if (_cachedToken != null) return _cachedToken;
    if (kIsWeb || Platform.isMacOS) {
      final prefs = await SharedPreferences.getInstance();
      _cachedToken = prefs.getString(AppConstants.jwtTokenKey);
    } else {
      _cachedToken = await _storage.read(key: AppConstants.jwtTokenKey);
    }
    return _cachedToken;
  }

  static Future<void> saveToken(String token) async {
    _cachedToken = token;
    if (kIsWeb || Platform.isMacOS) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.jwtTokenKey, token);
    } else {
      await _storage.write(key: AppConstants.jwtTokenKey, value: token);
    }
  }

  static Future<void> clearToken() async {
    _cachedToken = null;
    if (kIsWeb || Platform.isMacOS) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.jwtTokenKey);
    } else {
      await _storage.delete(key: AppConstants.jwtTokenKey);
    }
  }

  // ─── HTTP 헬퍼 ───────────────────────────────────────────

  /// 앱이 지금 쓰는 언어. 서버가 오류 문구를 이 언어로 돌려준다(055).
  ///
  /// 화면이 정한 언어를 여기에 알려 줘야 한다 — 기기 언어를 그대로 쓰면,
  /// 앱에서 스페인어를 골라 둔 사람에게 한국어 오류가 간다.
  static String uiLanguage = 'ko';

  /// 로그인 전에 쓰는 헤더. 토큰은 없지만 **언어는 있어야 한다** —
  /// 로그인 실패 문구는 스페인어 사용자가 이 앱에서 처음 만나는 오류다.
  static Map<String, String> get _publicHeaders => {
    'Content-Type': 'application/json',
    'Accept-Language': uiLanguage,
  };

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      ..._publicHeaders,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// 서버가 문구를 안 줬을 때 앱이 대신 짓는 말.
  ///
  /// 서버 문구는 나가는 길목에서 번역되지만(055) 이건 앱이 짓는 것이라
  /// 그 길목을 안 지난다. 그대로 두면 서버가 죽었을 때 — 하필 설명이 가장
  /// 필요한 때 — 스페인어 사용자에게 한국어가 뜬다.
  ///
  /// ARB 를 쓰지 않는 이유: 여기는 static 이라 BuildContext 가 없다.
  /// 셋뿐이므로 표를 곁에 둔다.
  /// **영어와 스페인어를 함께 적는다**(070). 서버가 내보내는 오류와 같은
  /// 꼴이어야 한다 — 서버에서 온 말과 여기서 지은 말이 화면에서 섞이는데,
  /// 하나는 두 언어이고 하나는 한 언어면 그것부터 이상해 보인다.
  static const _fallbacks = <String, String>{
    '서버 오류': 'Server error · Error del servidor',
    '수정이 잠겨 있습니다': 'Editing is locked · La edición está bloqueada',
    '확인이 필요합니다': 'Confirmation needed · Hace falta confirmar',
  };

  static String _say(String ko) => _fallbacks[ko] ?? ko;

  static Uri _uri(String path) => Uri.parse('${AppConstants.apiBaseUrl}$path');

  static Map<String, dynamic> _decode(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw ApiException(
        response.statusCode,
        (body as Map<String, dynamic>)['error'] ?? _say('서버 오류'),
      );
    }
    return body as Map<String, dynamic>;
  }

  static List<dynamic> _decodeList(http.Response response) {
    if (response.statusCode >= 400) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw ApiException(response.statusCode, body['error'] ?? _say('서버 오류'));
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  // ─── API 메서드 ──────────────────────────────────────────

  // 구글 ID 토큰 → JWT 교환
  static Future<Map<String, dynamic>> loginWithGoogle(String idToken) async {
    final response = await http.post(
      _uri('/auth/google'),
      headers: _publicHeaders,
      body: jsonEncode({'idToken': idToken}),
    );
    final data = _decode(response);
    await saveToken(data['token'] as String);
    return data;
  }

  // 웹: idToken 이 없을 때 accessToken 으로 로그인 (서버가 tokeninfo 로 검증)
  static Future<Map<String, dynamic>> loginWithGoogleAccessToken(
    String accessToken,
  ) async {
    final response = await http.post(
      _uri('/auth/google'),
      headers: _publicHeaders,
      body: jsonEncode({'accessToken': accessToken}),
    );
    final data = _decode(response);
    await saveToken(data['token'] as String);
    return data;
  }

  // Apple 로 로그인 — 아이폰이 준 identityToken 을 JWT 로 바꾼다.
  // 이름은 애플이 처음 한 번만 주므로 그때 함께 보낸다.
  static Future<Map<String, dynamic>> loginWithApple({
    required String identityToken,
    String? givenName,
    String? familyName,
  }) async {
    final response = await http.post(
      _uri('/auth/apple'),
      headers: _publicHeaders,
      body: jsonEncode({
        'identityToken': identityToken,
        'givenName': givenName,
        'familyName': familyName,
      }),
    );
    final data = _decode(response);
    await saveToken(data['token'] as String);
    return data;
  }

  // ─── 기기 열쇠 — 지문·얼굴로 로그인(093) ─────────────────
  //
  // 열쇠를 언제 꺼내도 되는지(지문·얼굴 확인)는 BiometricLogin 이 정한다.
  // 여기서는 주고받기만 한다.

  /// 로그인한 사람이 이 기기 전용 열쇠를 받는다. {keyId, secret}
  static Future<Map<String, dynamic>> enrollDeviceKey(String deviceName) async {
    final response = await http.post(
      _uri('/auth/device-key'),
      headers: await _headers(),
      body: jsonEncode({'deviceName': deviceName}),
    );
    return _decode(response);
  }

  /// 열쇠로 로그인한다. 로그인 표를 저장하고, 다음에 쓸 새 열쇠를 돌려준다.
  static Future<String> loginWithDeviceKey(String keyId, String secret) async {
    final response = await http.post(
      _uri('/auth/device-key/login'),
      headers: _publicHeaders,
      body: jsonEncode({'keyId': keyId, 'secret': secret}),
    );
    final data = _decode(response);
    await saveToken(data['token'] as String);
    return data['secret'] as String;
  }

  /// 열쇠를 지운다. 로그인 표가 끝났어도 열쇠로 확인하므로 지워진다.
  static Future<void> revokeDeviceKey(String keyId, String secret) async {
    final response = await http.delete(
      _uri('/auth/device-key'),
      headers: _publicHeaders,
      body: jsonEncode({'keyId': keyId, 'secret': secret}),
    );
    _decode(response);
  }

  /// 본인 계정 삭제. 수양회를 만든 사람이면 409 와 reason('owner'·'director').
  static Future<void> deleteMyAccount() async {
    final r = await http.delete(_uri('/auth/me'), headers: await _headers());
    if (r.statusCode == 409) {
      final body = jsonDecode(r.body) as Map<String, dynamic>;
      throw AccountDeleteBlockedException(body['reason'] as String? ?? '');
    }
    _decode(r);
  }

  static Future<Map<String, dynamic>?> getMe() async {
    final response = await http.get(
      _uri('/auth/me'),
      headers: await _headers(),
    );
    if (response.statusCode == 401) return null;
    return _decode(response);
  }

  // 개발용 테스트 로그인 (OAuth 생략)
  static Future<Map<String, dynamic>> devLogin({
    String email = 'dev@test.com',
    String name = '테스트 사용자',
  }) async {
    final response = await http.post(
      _uri('/auth/dev-login'),
      headers: _publicHeaders,
      body: jsonEncode({'email': email, 'name': name}),
    );
    final data = _decode(response);
    await saveToken(data['token'] as String);
    return data;
  }

  // 프로필 저장 (이름 확정, 나이, 지역)
  static Future<void> updateProfile({
    required String name,
    required int age,
    required String region,
  }) async {
    final response = await http.patch(
      _uri('/auth/profile'),
      headers: await _headers(),
      body: jsonEncode({'name': name, 'age': age, 'region': region}),
    );
    _decode(response);
  }

  // ─── 프로그램 ────────────────────────────────────────────

  static Future<Map<String, dynamic>?> getProgram(String id) async {
    final response = await http.get(
      _uri('/programs/$id'),
      headers: await _headers(),
    );
    if (response.statusCode == 404) return null;
    return _decode(response);
  }

  static Future<List<dynamic>> getMyPrograms() async {
    final response = await http.get(
      _uri('/programs'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  static Future<String> createProgram(Map<String, dynamic> data) async {
    final response = await http.post(
      _uri('/programs'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    if (response.statusCode == 409) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw DuplicateProgramException(body['existingId'] as String);
    }
    return (_decode(response)['id'] as String);
  }

  static Future<void> updateProgram(
    String programId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      _uri('/programs/$programId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    // 423 Locked: 시작일 이후 투어 옵션 수정 시도
    if (response.statusCode == 423) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw ApiException(423, body['error'] as String? ?? _say('수정이 잠겨 있습니다'));
    }
    _decode(response);
  }

  /// 수양회 삭제 (소유 리더만). 행을 지우지 않고 비활성화한다 —
  /// 등록·배정·배차 기록이 이 행을 참조한다.
  ///
  /// 등록자가 있으면 서버가 428 과 함께 이름 확인을 요구한다.
  /// [confirmName] 에 수양회 이름을 그대로 넣어 다시 호출한다.
  static Future<void> deleteProgram(
    String programId, {
    String? confirmName,
  }) async {
    final response = await http.delete(
      _uri('/programs/$programId'),
      headers: await _headers(),
      body: jsonEncode({'confirmName': confirmName}),
    );
    if (response.statusCode == 428) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw ConfirmNameRequiredException(
        (body['registrationCount'] as num?)?.toInt() ?? 0,
        body['error'] as String? ?? _say('확인이 필요합니다'),
      );
    }
    _decode(response);
  }

  // 할인 신청 판단 (리더 전용). 승인 금액은 여기서만 정해진다 —
  // 등록자가 보내는 저장 요청에는 금액도 상태도 담기지 않는다.
  static Future<void> decideDiscount(
    String programId,
    String registrationId, {
    required String status, // approved | rejected | requested
    num? amount,
    String? note,
  }) async {
    final response = await http.patch(
      _uri('/programs/$programId/registrations/$registrationId/discount'),
      headers: await _headers(),
      body: jsonEncode({'status': status, 'amount': amount, 'note': note}),
    );
    _decode(response);
  }

  static Future<Map<String, dynamic>?> getProgramStats(String programId) async {
    final response = await http.get(
      _uri('/programs/$programId/stats'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  // 준비 현황 (A003) — 준비 항목 + 국내/해외 코호트 + 막힌 사람을 한 번에
  static Future<Map<String, dynamic>?> getProgramReadiness(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/programs/$programId/readiness'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  // ─── QR 나눔 (031) ───────────────────────────────────────

  static Future<Map<String, dynamic>> getMyCard() async {
    final r = await http.get(_uri('/cards/me'), headers: await _headers());
    return _decode(r);
  }

  static Future<void> saveMyCard(Map<String, dynamic> body) async {
    final r = await http.put(
      _uri('/cards/me'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    _decode(r);
  }

  /// QR 을 새로 만든다. 예전 코드는 그 자리에서 무효가 된다.
  static Future<String> rotateShareToken() async {
    final r = await http.post(
      _uri('/cards/me/token'),
      headers: await _headers(),
    );
    return _decode(r)['shareToken'] as String;
  }

  /// 읽은 QR 의 명함을 미리 본다. 저장은 따로 눌러야 한다.
  static Future<Map<String, dynamic>> openCardByToken(String token) async {
    final r = await http.get(
      _uri('/cards/by-token/$token'),
      headers: await _headers(),
    );
    return _decode(r);
  }

  static Future<void> saveConnection({
    required String friendUserId,
    String? programId,
  }) async {
    final r = await http.post(
      _uri('/cards/connections'),
      headers: await _headers(),
      body: jsonEncode({'friendUserId': friendUserId, 'programId': ?programId}),
    );
    _decode(r);
  }

  static Future<List<dynamic>> getConnections() async {
    final r = await http.get(
      _uri('/cards/connections'),
      headers: await _headers(),
    );
    return _decodeList(r);
  }

  static Future<void> updateConnectionNote(String id, String? note) async {
    final r = await http.patch(
      _uri('/cards/connections/$id'),
      headers: await _headers(),
      body: jsonEncode({'note': note}),
    );
    _decode(r);
  }

  static Future<void> deleteConnection(String id) async {
    final r = await http.delete(
      _uri('/cards/connections/$id'),
      headers: await _headers(),
    );
    _decode(r);
  }

  /// 나를 저장한 사람들. 하나씩 끊을 수 있다.
  static Future<List<dynamic>> getSavedBy() async {
    final r = await http.get(
      _uri('/cards/saved-by'),
      headers: await _headers(),
    );
    return _decodeList(r);
  }

  static Future<void> revokeSavedBy(String id) async {
    final r = await http.delete(
      _uri('/cards/saved-by/$id'),
      headers: await _headers(),
    );
    _decode(r);
  }

  // ─── 파일 업로드 · 자료실 ────────────────────────────────

  /// 파일 한 개를 올리고 서버가 준 경로를 돌려준다.
  ///
  /// 바이트를 그대로 보낸다(application/octet-stream). base64 로 감싸면
  /// 33% 가 부풀어 교재 PDF 에서 손해가 크다.
  static Future<Map<String, dynamic>> uploadFile(
    List<int> bytes,
    String kind,
  ) async {
    final response = await http.post(
      _uri('/media?kind=$kind'),
      headers: {
        ...await _headers(),
        'Content-Type': 'application/octet-stream',
      },
      body: bytes,
    );
    return _decode(response);
  }

  /// 자료실 목록. 참가자는 공개된 것만, 담당자는 all=true 로 전부.
  static Future<List<dynamic>> getLibrary(
    String programId, {
    bool all = false,
  }) async {
    final response = await http.get(
      _uri('/library/$programId${all ? '/all' : ''}'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  static Future<Map<String, dynamic>?> addLibraryItem(
    String programId,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      _uri('/library/$programId'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  static Future<void> updateLibraryItem(
    String programId,
    String id,
    Map<String, dynamic> body,
  ) async {
    final response = await http.patch(
      _uri('/library/$programId/$id'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    _decode(response);
  }

  static Future<void> deleteLibraryItem(String programId, String id) async {
    final response = await http.delete(
      _uri('/library/$programId/$id'),
      headers: await _headers(),
    );
    _decode(response);
  }

  /// 참가비를 못 고른 사람을 한 등급으로 맞추고 총액을 다시 계산한다.
  /// 이미 고른 사람은 건드리지 않는다.
  static Future<int> backfillFeeTier(String programId, String tier) async {
    final r = await http.post(
      _uri('/programs/$programId/fee-tier-backfill'),
      headers: await _headers(),
      body: jsonEncode({'tier': tier}),
    );
    return (_decode(r)['updated'] as num?)?.toInt() ?? 0;
  }

  // 식사 제한 명단 — 준비 현황의 식사 카드를 열면 나온다.
  // { program, total, skips_breakfast, people[] }
  static Future<Map<String, dynamic>?> getProgramMeals(String programId) async {
    final response = await http.get(
      _uri('/programs/$programId/meals'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  /// 투어별 신청 상황 (담당자 전용).
  static Future<Map<String, dynamic>?> getTourSignups(String programId) async {
    final response = await http.get(
      _uri('/programs/$programId/tour-signups'),
      headers: await _headers(),
    );
    return _decode(response) as Map<String, dynamic>?;
  }

  /// 투어 때 오가는 비행기를 날짜·편별로(081, 담당자 전용).
  static Future<Map<String, dynamic>?> getTourFlights(String programId) async {
    final response = await http.get(
      _uri('/programs/$programId/tour-flights'),
      headers: await _headers(),
    );
    return _decode(response) as Map<String, dynamic>?;
  }

  /// 투어별 신청자 — 참가자도 볼 수 있는 쪽(062).
  ///
  /// 위의 getTourSignups 와 다르다. 그쪽은 담당자용이라 성별·나이·제출
  /// 여부가 들어 있다. 여기서는 이름과 소속만 온다.
  static Future<Map<String, dynamic>?> getOptionSignups(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/programs/$programId/option-signups'),
      headers: await _headers(),
    );
    return _decode(response) as Map<String, dynamic>?;
  }

  // ── 봉사 담당자 배정 (039) ─────────────────────────────────

  /// 역할별 배정 현황 (담당자 전용).
  static Future<Map<String, dynamic>?> getServiceBoard(String programId) async {
    final response = await http.get(
      _uri('/service-signups/$programId/board'),
      headers: await _headers(),
    );
    return _decode(response) as Map<String, dynamic>?;
  }

  // ── 수양회 관리자 ─────────────────────────────────────────

  /// 이 수양회를 관리할 사람. 만든 사람도 함께 온다(is_owner).
  static Future<List<dynamic>> getProgramAdmins(String programId) async {
    final response = await http.get(
      _uri('/admins/programs/$programId'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 관리자 추가. registrationId(명단에서 고름) 또는 email 중 하나.
  static Future<Map<String, dynamic>> addProgramAdmin(
    String programId,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      _uri('/admins/programs/$programId'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  /// 맡은 분야 바꾸기(059). 빈 목록이면 전부.
  static Future<Map<String, dynamic>> setAdminScopes(
    String programId,
    String userId,
    List<String> scopes,
  ) async {
    final response = await http.patch(
      _uri('/admins/programs/$programId/$userId'),
      headers: await _headers(),
      body: jsonEncode({'scopes': scopes}),
    );
    return _decode(response);
  }

  /// 관리자 제거. 만든 사람은 서버가 막는다.
  static Future<Map<String, dynamic>> removeProgramAdmin(
    String programId,
    String userId,
  ) async {
    final response = await http.delete(
      _uri('/admins/programs/$programId/$userId'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  /// 역할·필요 인원 구성 저장.
  static Future<Map<String, dynamic>> saveServiceRoles(
    String programId,
    List<Map<String, dynamic>> roles,
  ) async {
    final response = await http.put(
      _uri('/service-signups/$programId/roles'),
      headers: await _headers(),
      body: jsonEncode({'roles': roles}),
    );
    return _decode(response);
  }

  /// 참가자를 역할에 지명한다. 부탁이지 확정이 아니다 — 본인이 수락해야 한다.
  /// 한 사람에게 봉사를 부탁한다.
  ///
  /// 여럿을 한 번에 부탁할 수 있다 — [serviceKeys] 로 보내면 알림도 한 통만
  /// 간다. 역할마다 따로 부르면 받는 사람이 세 번 울린다.
  static Future<Map<String, dynamic>> inviteToService(
    String programId, {
    required String registrationId,
    String? serviceKey,
    List<String>? serviceKeys,
  }) async {
    final keys = serviceKeys ?? [?serviceKey];
    assert(keys.isNotEmpty, '역할을 하나는 주어야 합니다');
    final response = await http.post(
      _uri('/service-signups/$programId/invite'),
      headers: await _headers(),
      body: jsonEncode({'registrationId': registrationId, 'serviceKeys': keys}),
    );
    return _decode(response);
  }

  /// 확정 · 반려 · 책임자 지정.
  static Future<Map<String, dynamic>> patchServiceSignup(
    String programId,
    String signupId,
    Map<String, dynamic> body,
  ) async {
    final response = await http.patch(
      _uri('/service-signups/$programId/$signupId'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  /// 나에게 온 봉사 부탁.
  static Future<List<dynamic>> getMyServiceInvites(String programId) async {
    final response = await http.get(
      _uri('/service-signups/$programId/invites'),
      headers: await _headers(),
    );
    // 목록은 _decodeList 로 받는다. _decode 는 Map 을 돌려주므로 캐스트가
    // 통과해도 실행할 때 터진다.
    return _decodeList(response);
  }

  /// 전체에게 도움을 청한다 (담당자).
  static Future<Map<String, dynamic>> sendServiceCall(
    String programId,
    String serviceKey, {
    String? message,
  }) async {
    final response = await http.post(
      _uri('/service-signups/$programId/calls'),
      headers: await _headers(),
      body: jsonEncode({
        'serviceKey': serviceKey,
        if (message != null && message.isNotEmpty) 'message': message,
      }),
    );
    return _decode(response);
  }

  /// 요청 닫기 (담당자).
  static Future<Map<String, dynamic>> closeServiceCall(
    String programId,
    String callId,
  ) async {
    final response = await http.patch(
      _uri('/service-signups/$programId/calls/$callId'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  /// 나에게 열려 있는 모집 (참가자).
  static Future<List<dynamic>> getOpenServiceCalls(String programId) async {
    final response = await http.get(
      _uri('/service-signups/$programId/open'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 제가 하겠습니다 (참가자). 손을 든 것이지 확정이 아니다.
  static Future<Map<String, dynamic>> applyToService(
    String programId,
    String serviceKey,
  ) async {
    final response = await http.post(
      _uri('/service-signups/$programId/apply'),
      headers: await _headers(),
      body: jsonEncode({'serviceKey': serviceKey}),
    );
    return _decode(response);
  }

  // ── 공지 (044) ─────────────────────────────────────────────

  /// 지난 공지 (담당자).
  static Future<List<dynamic>> getAnnouncements(String programId) async {
    final response = await http.get(
      _uri('/announcements/$programId'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 나라별 사람 수 — 나라를 골라 보낼 때 (담당자, 2026-11).
  /// 대상마다 몇 명에게 가는가(2026-12). 보내기 전에 인원을 보여 준다.
  static Future<Map<String, dynamic>> getAnnouncementAudiences(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/announcements/$programId/audiences'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<List<dynamic>> getAnnouncementCountries(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/announcements/$programId/countries'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 나에게 온 공지 (참가자, 083). 수양회 여럿의 것을 모아 온다.
  static Future<List<dynamic>> getMyAnnouncements() async {
    final response = await http.get(
      _uri('/announcements/mine'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 읽음 표시. ids 가 없으면 나에게 온 것 전부.
  static Future<void> markAnnouncementsRead([List<String>? ids]) async {
    final response = await http.post(
      _uri('/announcements/mine/read'),
      headers: await _headers(),
      body: jsonEncode({'ids': ?ids}),
    );
    _decode(response);
  }

  /// 공지 보내기. 받는 사람을 좁힐 수 있다 — 전체·한 숙소·한 말씀조 등.
  static Future<Map<String, dynamic>> sendAnnouncement(
    String programId, {
    required String body,
    String audienceKind = 'all',
    String? audienceId,
    String? title,
    bool special = false,
  }) async {
    final response = await http.post(
      _uri('/announcements/$programId'),
      headers: await _headers(),
      body: jsonEncode({
        'body': body,
        if (title != null && title.isNotEmpty) 'title': title,
        'audience': {'kind': audienceKind, 'id': ?audienceId},
        if (special) 'special': true,
      }),
    );
    return _decode(response);
  }

  /// 특별 메시지 "확인했습니다"(085). 읽음도 함께 적힌다.
  static Future<void> ackAnnouncement(String id) async {
    final response = await http.post(
      _uri('/announcements/mine/ack'),
      headers: await _headers(),
      body: jsonEncode({'id': id}),
    );
    _decode(response);
  }

  /// 특별 메시지를 아직 확인하지 않은 사람 — 이름·나라·방(085).
  static Future<List<dynamic>> getUnackedAnnouncement(
    String programId,
    String id,
  ) async {
    final response = await http.get(
      _uri('/announcements/$programId/$id/unacked'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 수락 · 거절 (본인).
  static Future<Map<String, dynamic>> respondToServiceInvite(
    String programId,
    String signupId, {
    required bool accepted,
  }) async {
    final response = await http.post(
      _uri('/service-signups/$programId/$signupId/respond'),
      headers: await _headers(),
      body: jsonEncode({'accepted': accepted}),
    );
    return _decode(response);
  }

  static Future<List<dynamic>> getProgramRegistrations(String programId) async {
    final response = await http.get(
      _uri('/programs/$programId/registrations'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  // ─── 등록 ────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> getMyRegistration(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/registrations/$programId/me'),
      headers: await _headers(),
    );
    if (response.statusCode == 404) return null;
    if (response.body.isEmpty || response.body == 'null') return null;
    return _decode(response);
  }

  static Future<void> saveRegistration(
    String programId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      _uri('/registrations/$programId/me'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  static Future<void> submitRegistration(String programId) async {
    final response = await http.post(
      _uri('/registrations/$programId/me/submit'),
      headers: await _headers(),
    );
    _decode(response);
  }

  /// 본인이 참석을 취소한다(076). 다시 [submitRegistration] 하면 풀린다.
  static Future<void> cancelMyRegistration(
    String programId, {
    String? reason,
    String? reasonCode,
  }) async {
    final response = await http.post(
      _uri('/registrations/$programId/me/cancel'),
      headers: await _headers(),
      body: jsonEncode({'reason': ?reason, 'reasonCode': ?reasonCode}),
    );
    _decode(response);
  }

  /// 내가 적은 등록들 — 첫 화면의 "내 수양회" 카드(082).
  static Future<List<dynamic>> getMyRegistrations() async {
    final response = await http.get(
      _uri('/registrations/mine'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  // ─── 리더 ────────────────────────────────────────────────

  /// 리더 등록. 지부는 "지부장이신가요?" 확인 화면이 찾아낸 값을 함께 보낸다 —
  /// 서버가 같은 대응표를 따로 들고 있으면 지부 목록이 바뀔 때 어긋난다(033).
  static Future<String> registerAsLeader(
    String name, {
    String? chapter,
    String? nationIso,
  }) async {
    final response = await http.post(
      _uri('/leaders/register'),
      headers: await _headers(),
      body: jsonEncode({
        'name': name,
        'chapter': ?chapter,
        'nationIso': ?nationIso,
      }),
    );
    final data = _decode(response);
    // 리더 권한이 포함된 새 JWT 저장
    await saveToken(data['token'] as String);
    return data['leaderId'] as String;
  }

  /// 이미 리더인 사람의 지부를 채운다(033 이전에 등록한 사람).
  /// 실패해도 조용히 넘긴다 — 알림은 부가 기능이고, 여기서 막히면
  /// 로그인 직후 화면이 서지 않는다.
  static Future<void> updateLeaderChapter({
    required String chapter,
    required String nationIso,
  }) async {
    try {
      await http.patch(
        _uri('/leaders/me/chapter'),
        headers: await _headers(),
        body: jsonEncode({'chapter': chapter, 'nationIso': nationIso}),
      );
    } catch (_) {}
  }

  /// 우리 지부 지부장이 만든 수양회. 서버가 내 등록서를 보고 판단한다 —
  /// 앱이 "내 지부는 이것" 이라고 보내오게 하면 아무 지부나 적어 남의
  /// 수양회 UUID 를 받아 갈 수 있다.
  static Future<List<dynamic>> getChapterPrograms() async {
    final response = await http.get(
      _uri('/programs/for-my-chapter'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  // ─── 입금 ────────────────────────────────────────────────

  static Future<void> registerPayment(Map<String, dynamic> data) async {
    final response = await http.post(
      _uri('/payments'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  static Future<void> confirmPayment(String paymentId, {String? note}) async {
    final response = await http.patch(
      _uri('/payments/$paymentId/confirm'),
      headers: await _headers(),
      body: jsonEncode({'note': note}),
    );
    _decode(response);
  }

  static Future<void> rejectPayment(String paymentId, {String? note}) async {
    final response = await http.patch(
      _uri('/payments/$paymentId/reject'),
      headers: await _headers(),
      body: jsonEncode({'note': note}),
    );
    _decode(response);
  }

  // ─── 일정 ────────────────────────────────────────────────

  static Future<List<dynamic>> getSchedules(String programId) async {
    final response = await http.get(
      _uri('/schedules/$programId'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  static Future<Map<String, dynamic>> createSchedule(
    String programId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      _uri('/schedules/$programId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return _decode(response);
  }

  static Future<void> updateSchedule(
    String programId,
    String scheduleId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      _uri('/schedules/$programId/$scheduleId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  static Future<void> deleteSchedule(
    String programId,
    String scheduleId,
  ) async {
    final response = await http.delete(
      _uri('/schedules/$programId/$scheduleId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // ─── SOS ─────────────────────────────────────────────────

  static Future<Map<String, dynamic>> sendSos({
    required String programId,
    required String situationType,
    double? latitude,
    double? longitude,
    String? message,
    String? realName,
  }) async {
    final response = await http.post(
      _uri('/sos'),
      headers: await _headers(),
      body: jsonEncode({
        'programId': programId,
        'situationType': situationType,
        'latitude': ?latitude,
        'longitude': ?longitude,
        'message': ?message,
        'realName': ?realName,
      }),
    );
    return _decode(response);
  }

  static Future<List<dynamic>> getSosAlerts(String programId) async {
    final response = await http.get(
      _uri('/sos/$programId'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  static Future<void> resolveSos(String alertId) async {
    final response = await http.patch(
      _uri('/sos/$alertId/resolve'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // ─── 편성 준비: 숙소(rooms) ───────────────────────────────

  // { rooms: [...], summary: {...} }
  static Future<Map<String, dynamic>> getRooms(String programId) async {
    final response = await http.get(
      _uri('/rooms/$programId'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<void> createRoom(
    String programId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      _uri('/rooms/$programId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  // 일괄 생성: { namePattern, startNumber, count, floor, roomType, capacity, gender }
  static Future<int> bulkCreateRooms(
    String programId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      _uri('/rooms/$programId/bulk'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return (_decode(response)['created'] as num).toInt();
  }

  static Future<void> updateRoom(
    String programId,
    String roomId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      _uri('/rooms/$programId/$roomId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  static Future<void> deleteRoom(String programId, String roomId) async {
    final response = await http.delete(
      _uri('/rooms/$programId/$roomId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // ─── 편성 준비: 말씀조(groups) ────────────────────────────

  // { groups: [...], summary: {...} }
  static Future<Map<String, dynamic>> getGroups(String programId) async {
    final response = await http.get(
      _uri('/groups/$programId'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<void> createGroup(
    String programId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      _uri('/groups/$programId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  // 조 일괄 생성: { count, namePattern? }
  static Future<int> generateGroups(
    String programId,
    int count, {
    String? namePattern,
  }) async {
    final response = await http.post(
      _uri('/groups/$programId/generate'),
      headers: await _headers(),
      body: jsonEncode({'count': count, 'namePattern': ?namePattern}),
    );
    return (_decode(response)['created'] as num).toInt();
  }

  static Future<void> updateGroup(
    String programId,
    String groupId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      _uri('/groups/$programId/$groupId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  static Future<void> deleteGroup(String programId, String groupId) async {
    final response = await http.delete(
      _uri('/groups/$programId/$groupId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // ─── 지목(buddy requests) ─────────────────────────────────

  // 지목 후보(나 제외 등록자)
  static Future<List<dynamic>> getBuddyCandidates(String programId) async {
    final response = await http.get(
      _uri('/buddy-requests/$programId/candidates'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  // { sent: [...], received: [...] }
  static Future<Map<String, dynamic>> getMyBuddyRequests(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/buddy-requests/$programId/me'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  // kind: 'roommate' | 'group'
  // relation: 'peer' | 'family'
  //   성별이 다른 사람에게 룸메이트를 요청하려면 'family' 여야 한다(022).
  //   서버는 상대의 수락이 있어야만 실제로 같은 방에 넣는다.
  static Future<void> sendBuddyRequest(
    String programId,
    String toRegistrationId,
    String kind, {
    String relation = 'peer',
  }) async {
    final response = await http.post(
      _uri('/buddy-requests/$programId'),
      headers: await _headers(),
      body: jsonEncode({
        'toRegistrationId': toRegistrationId,
        'kind': kind,
        'relation': relation,
      }),
    );
    _decode(response);
  }

  // action: 'accept' | 'decline'
  static Future<void> respondBuddyRequest(
    String programId,
    String requestId,
    String action,
  ) async {
    final response = await http.patch(
      _uri('/buddy-requests/$programId/$requestId/$action'),
      headers: await _headers(),
    );
    _decode(response);
  }

  static Future<void> cancelBuddyRequest(
    String programId,
    String requestId,
  ) async {
    final response = await http.delete(
      _uri('/buddy-requests/$programId/$requestId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // ─── 동반자(companions) ───────────────────────────────────

  static Future<List<dynamic>> getMyCompanions(String programId) async {
    final response = await http.get(
      _uri('/companions/$programId/me'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  // companions: 각 항목 { realName, bibleName, gender, age, language, branch,
  //                       sameFlightAsPrimary, arrivalFlight, departureFlight, needsPickup }
  //
  // 저장된 줄들을 보낸 순서대로 돌려준다. 새로 넣은 사람의 id 가 여기서
  // 처음 생긴다 — 다음 저장 때 그 id 를 보내야 같은 사람으로 고쳐진다(078).
  static Future<List<Map<String, dynamic>>> saveMyCompanions(
    String programId,
    List<Map<String, dynamic>> companions,
  ) async {
    final response = await http.put(
      _uri('/companions/$programId/me'),
      headers: await _headers(),
      body: jsonEncode({'companions': companions}),
    );
    final data = _decode(response);
    return ((data['companions'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  /// 담당자가 한 사람의 동반자를 읽는다. 본인 화면과 같은 모양이다.
  static Future<List<dynamic>> getCompanionsAdmin(
    String programId,
    String registrationId,
  ) async {
    final response = await http.get(
      _uri('/programs/$programId/registrations/$registrationId/companions'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 담당자가 한 사람의 동반자 목록을 맞춘다. 저장된 줄을 보낸 순서대로 준다.
  static Future<List<Map<String, dynamic>>> saveCompanionsAdmin(
    String programId,
    String registrationId,
    List<Map<String, dynamic>> companions,
  ) async {
    final response = await http.put(
      _uri('/programs/$programId/registrations/$registrationId/companions'),
      headers: await _headers(),
      body: jsonEncode({'companions': companions}),
    );
    final data = _decode(response);
    return ((data['companions'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  /// 담당자가 한 사람의 투어와 동반자마다의 투어를 맞춘다(080).
  /// [companionTours] 는 { 투어 id: [동반자 id] }. 박수·낼 돈은 서버가 다시 센다.
  static Future<Map<String, dynamic>> updateToursAdmin(
    String programId,
    String registrationId, {
    required List<String> selectedOptions,
    required Map<String, List<String>> companionTours,
  }) async {
    final response = await http.put(
      _uri('/programs/$programId/registrations/$registrationId/tours'),
      headers: await _headers(),
      body: jsonEncode({
        'selectedOptions': selectedOptions,
        'companionTours': companionTours,
      }),
    );
    return _decode(response);
  }

  /// 이 투어에 함께 가는 동반자를 정한다(080). 목록에 없는 동반자는 이
  /// 투어에서 빠진다. 다른 투어의 선택은 그대로다.
  static Future<void> setCompanionTours(
    String programId,
    String optionId,
    List<String> companionIds,
  ) async {
    final response = await http.put(
      _uri('/companions/$programId/me/tours/$optionId'),
      headers: await _headers(),
      body: jsonEncode({'companionIds': companionIds}),
    );
    _decode(response);
  }

  // ─── 배정(assignments) — 관리자 ───────────────────────────

  // { rooms: [...], unassigned: [...] }
  static Future<Map<String, dynamic>> getRoomAssignments(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/assignments/$programId/rooms'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  // { groups: [...], unassigned: [...] }
  static Future<Map<String, dynamic>> getGroupAssignments(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/assignments/$programId/groups'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  // { assigned, unplaced: [...] }
  static Future<Map<String, dynamic>> autoAssignRooms(String programId) async {
    final response = await http.post(
      _uri('/assignments/$programId/rooms/auto'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  // { assigned }
  static Future<Map<String, dynamic>> autoAssignGroups(String programId) async {
    final response = await http.post(
      _uri('/assignments/$programId/groups/auto'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<void> assignToRoom(
    String programId,
    String roomId,
    String registrationId,
  ) async {
    final response = await http.post(
      _uri('/assignments/$programId/rooms/assign'),
      headers: await _headers(),
      body: jsonEncode({'roomId': roomId, 'registrationId': registrationId}),
    );
    _decode(response);
  }

  static Future<void> unassignFromRoom(
    String programId,
    String registrationId,
  ) async {
    final response = await http.delete(
      _uri('/assignments/$programId/rooms/$registrationId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  /// 담당자가 한 사람의 등록 완료 여부와 입금을 손본다.
  ///
  /// [payment] 에 null 을 주면 입금 줄을 지운다 — 잘못 적었을 때 되돌릴
  /// 길이 그것뿐이다. 보내지 않으면 손대지 않는다.
  static Future<Map<String, dynamic>> updateRegistrationAdmin(
    String programId,
    String registrationId, {
    bool? submitted,
    Object? payment = _unset,
    // 기본 정보 — 넣은 칸만 바뀐다(realName · bibleName · country · branch ·
    // gender · age · phone · foodRequirements · feeTier).
    Map<String, dynamic>? profile,
  }) async {
    final response = await http.patch(
      _uri('/programs/$programId/registrations/$registrationId'),
      headers: await _headers(),
      body: jsonEncode({
        'submitted': ?submitted,
        'profile': ?profile,
        if (!identical(payment, _unset)) 'payment': payment,
      }),
    );
    return _decode(response);
  }

  /// 담당자가 한 사람의 비행 일정·전후 숙박을 고친다.
  ///
  /// [changes] 에 넣은 칸만 바뀐다(arrivalFlight · departureFlight ·
  /// hotelOptionKey · hotelBeforeSelf · hotelAfterSelf · hotelNightsBefore ·
  /// hotelNightsAfter). 항공편에 null 을 주면 그 항공편을 지운다.
  /// 박수와 낼 돈은 서버가 비행 일정에서 다시 센다.
  static Future<Map<String, dynamic>> updateTravelAdmin(
    String programId,
    String registrationId,
    Map<String, dynamic> changes,
  ) async {
    final response = await http.patch(
      _uri('/programs/$programId/registrations/$registrationId/travel'),
      headers: await _headers(),
      body: jsonEncode(changes),
    );
    return _decode(response);
  }

  /// 도착하는 사람의 마중·숙소를 적는다(086).
  ///
  /// [pickupBy] · [lodging] 중 넣은 칸만 바뀐다. 빈 글은 지운다.
  static Future<Map<String, dynamic>> updateArrivalCare(
    String programId,
    String registrationId, {
    String? greeter,
    String? pickupBy,
    String? lodging,
    String? afterLodging,
    String? departureDriver,
    String? departureNote,
  }) async {
    final response = await http.patch(
      _uri('/programs/$programId/registrations/$registrationId/arrival-care'),
      headers: await _headers(),
      body: jsonEncode({
        'greeter': ?greeter,
        'pickupBy': ?pickupBy,
        'lodging': ?lodging,
        'afterLodging': ?afterLodging,
        'departureDriver': ?departureDriver,
        'departureNote': ?departureNote,
      }),
    );
    return _decode(response);
  }

  // ─── 참석 취소 (076) ──────────────────────────────────────

  /// 담당자가 대신 참석을 취소한다.
  static Future<void> cancelRegistrationAdmin(
    String programId,
    String registrationId, {
    String? reason,
    String? reasonCode,
  }) async {
    final response = await http.post(
      _uri('/programs/$programId/registrations/$registrationId/cancel'),
      headers: await _headers(),
      body: jsonEncode({'reason': ?reason, 'reasonCode': ?reasonCode}),
    );
    _decode(response);
  }

  /// 담당자가 등록을 대신 만든다(084). 만든 등록의 id 를 돌려준다.
  ///
  /// [email] 을 주면 그 사람이 그 이메일로 로그인할 때 이 등록이 계정에
  /// 붙는다. 같은 이름의 등록이 있거나 그 계정에 이미 등록이 있으면
  /// [RegistrationConflictException] 을 던진다.
  static Future<String> createRegistrationAdmin(
    String programId, {
    required Map<String, dynamic> profile,
    String? email,
    bool allowDuplicate = false,
  }) async {
    final response = await http.post(
      _uri('/programs/$programId/registrations'),
      headers: await _headers(),
      body: jsonEncode({
        'profile': profile,
        'email': ?email,
        'allowDuplicate': allowDuplicate,
      }),
    );
    if (response.statusCode == 409) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw RegistrationConflictException(
        '${body['conflict'] ?? ''}',
        '${body['id'] ?? ''}',
        '${body['error'] ?? ''}',
      );
    }
    return _decode(response)['id'] as String;
  }

  /// 취소를 되돌린다. 방·조·차량 자리는 돌아오지 않는다.
  static Future<void> restoreRegistrationAdmin(
    String programId,
    String registrationId,
  ) async {
    final response = await http.post(
      _uri('/programs/$programId/registrations/$registrationId/restore'),
      headers: await _headers(),
    );
    _decode(response);
  }

  static Future<List<dynamic>> getCancelledRegistrations(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/programs/$programId/registrations/cancelled'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 환불함 표시(082). [amount] 를 비우면 낸 돈 전부로 적힌다.
  static Future<void> markRefund(
    String programId,
    String registrationId, {
    num? amount,
  }) async {
    final response = await http.post(
      _uri('/programs/$programId/registrations/$registrationId/refund'),
      headers: await _headers(),
      body: jsonEncode({'amount': ?amount}),
    );
    _decode(response);
  }

  static Future<void> undoRefund(
    String programId,
    String registrationId,
  ) async {
    final response = await http.delete(
      _uri('/programs/$programId/registrations/$registrationId/refund'),
      headers: await _headers(),
    );
    _decode(response);
  }

  /// 취소·되살리기·다시 제출·환불 기록 — 누가 언제(082).
  static Future<List<dynamic>> getCancelLog(String programId) async {
    final response = await http.get(
      _uri('/programs/$programId/cancel-log'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  // ─── 장부 (053) ──────────────────────────────────────────

  static Future<Map<String, dynamic>> getLedger(String programId) async {
    final response = await http.get(
      _uri('/ledger/$programId'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  /// 오늘 환율(054). ARS 는 블루, 나머지는 일반 환율표.
  ///
  /// 못 가져오면 available:false 로 온다 — 그때는 화면이 손으로 넣게 한다.
  static Future<Map<String, dynamic>> getFxRate(
    String programId,
    String currency,
  ) async {
    final response = await http.get(
      _uri('/ledger/$programId/rate?currency=$currency'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<void> addLedgerEntry(
    String programId,
    Map<String, dynamic> entry,
  ) async {
    final response = await http.post(
      _uri('/ledger/$programId'),
      headers: await _headers(),
      body: jsonEncode(entry),
    );
    _decode(response);
  }

  static Future<void> updateLedgerEntry(
    String programId,
    String entryId,
    Map<String, dynamic> entry,
  ) async {
    final response = await http.patch(
      _uri('/ledger/$programId/$entryId'),
      headers: await _headers(),
      body: jsonEncode(entry),
    );
    _decode(response);
  }

  static Future<void> deleteLedgerEntry(
    String programId,
    String entryId,
  ) async {
    final response = await http.delete(
      _uri('/ledger/$programId/$entryId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  /// 내 텔레그램 연결 상태와 연결 링크(047).
  static Future<Map<String, dynamic>> getTelegramLink(String programId) async {
    final response = await http.get(
      _uri('/telegram/$programId/link'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  /// 봇에게 /start 를 보냈는지 확인한다. 연결됐으면 linked:true 로 온다.
  static Future<Map<String, dynamic>> checkTelegramLink(
    String programId,
  ) async {
    final response = await http.post(
      _uri('/telegram/$programId/link/check'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<Map<String, dynamic>> unlinkTelegram(String programId) async {
    final response = await http.delete(
      _uri('/telegram/$programId/link'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  /// 방장을 세운다. [registrationId] 가 null 이면 내린다.
  static Future<void> setRoomLeader(
    String programId,
    String roomId,
    String? registrationId,
  ) async {
    final response = await http.put(
      _uri('/assignments/$programId/rooms/$roomId/leader'),
      headers: await _headers(),
      body: jsonEncode({'registrationId': registrationId}),
    );
    _decode(response);
  }

  /// 조장을 세운다(그 조에 든 사람만). null 이면 조장을 내린다.
  static Future<void> setGroupLeader(
    String programId,
    String groupId,
    String? registrationId,
  ) async {
    final response = await http.put(
      _uri('/assignments/$programId/groups/$groupId/leader'),
      headers: await _headers(),
      body: jsonEncode({'registrationId': registrationId}),
    );
    _decode(response);
  }

  static Future<void> assignToGroup(
    String programId,
    String groupId,
    String registrationId,
  ) async {
    final response = await http.post(
      _uri('/assignments/$programId/groups/assign'),
      headers: await _headers(),
      body: jsonEncode({'groupId': groupId, 'registrationId': registrationId}),
    );
    _decode(response);
  }

  static Future<void> unassignFromGroup(
    String programId,
    String registrationId,
  ) async {
    final response = await http.delete(
      _uri('/assignments/$programId/groups/$registrationId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // ─── 운행 배차(transport) — F5 ────────────────────────────

  // { direction, runs: [...], unassigned: [...] }
  static Future<Map<String, dynamic>> getTransportRuns(
    String programId,
    String direction,
  ) async {
    final response = await http.get(
      _uri('/transport/$programId/runs?direction=$direction'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<String> createRun(
    String programId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      _uri('/transport/$programId/runs'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return _decode(response)['id'] as String;
  }

  static Future<void> updateRun(
    String programId,
    String runId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      _uri('/transport/$programId/runs/$runId'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    _decode(response);
  }

  static Future<void> deleteRun(String programId, String runId) async {
    final response = await http.delete(
      _uri('/transport/$programId/runs/$runId'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // { assigned, unassigned }
  static Future<Map<String, dynamic>> autoDispatch(
    String programId,
    String direction,
  ) async {
    final response = await http.post(
      _uri('/transport/$programId/runs/auto?direction=$direction'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<void> assignToRun(
    String programId,
    String runId, {
    String? registrationId,
    String? companionId,
  }) async {
    final response = await http.post(
      _uri('/transport/$programId/runs/$runId/assign'),
      headers: await _headers(),
      body: jsonEncode({
        'registrationId': ?registrationId,
        'companionId': ?companionId,
      }),
    );
    _decode(response);
  }

  static Future<void> unassignFromRun(
    String programId,
    String runId, {
    String? registrationId,
    String? companionId,
  }) async {
    final response = await http.delete(
      _uri('/transport/$programId/runs/$runId/pax'),
      headers: await _headers(),
      body: jsonEncode({
        'registrationId': ?registrationId,
        'companionId': ?companionId,
      }),
    );
    _decode(response);
  }

  /// 내 방·조·확정된 봉사·비행(2026-12). 수양회 이틀 전부터 홈에 보인다.
  static Future<Map<String, dynamic>> getMyAssignment(String programId) async {
    final response = await http.get(
      _uri('/assignments/$programId/mine'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  // ── 조·숙소 변경 요구 (090) ─────────────────────────────────
  // 담당자에게 남기는 부탁. 이름을 적은 상대에게는 보이지 않는다.

  static Future<List<dynamic>> getMyChangeRequests(String programId) async {
    final response = await http.get(
      _uri('/change-requests/$programId/mine'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// [kind] 'language' 면 [languages], 'with' 면 [aboutGroup]·[aboutRoom] 중
  /// 하나와 [targetName].
  static Future<Map<String, dynamic>> createChangeRequest(
    String programId, {
    required String kind,
    List<String> languages = const [],
    bool aboutGroup = false,
    bool aboutRoom = false,
    String? targetName,
    String? note,
  }) async {
    final response = await http.post(
      _uri('/change-requests/$programId'),
      headers: await _headers(),
      body: jsonEncode({
        'kind': kind,
        'languages': languages,
        'aboutGroup': aboutGroup,
        'aboutRoom': aboutRoom,
        'targetName': ?targetName,
        'note': ?note,
      }),
    );
    return _decode(response);
  }

  /// 담당자: 맡은 쪽(조·숙소)의 요구 전부. 서버가 분야로 거른다.
  static Future<List<dynamic>> getProgramChangeRequests(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/change-requests/$programId'),
      headers: await _headers(),
    );
    return _decodeList(response);
  }

  /// 담당자: open | done | dismissed.
  static Future<void> setChangeRequestStatus(
    String programId,
    String id,
    String status,
  ) async {
    final response = await http.patch(
      _uri('/change-requests/$programId/$id'),
      headers: await _headers(),
      body: jsonEncode({'status': status}),
    );
    _decode(response);
  }

  // ── 조·숙소 공개 (091) ────────────────────────────────────
  // { publishedAt } — null 이면 공개 전.
  static Future<Map<String, dynamic>> getAssignmentsPublish(
    String programId,
  ) async {
    final response = await http.get(
      _uri('/assignments/$programId/publish'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<Map<String, dynamic>> setAssignmentsPublished(
    String programId,
    bool published,
  ) async {
    final response = await http.put(
      _uri('/assignments/$programId/publish'),
      headers: await _headers(),
      body: jsonEncode({'published': published}),
    );
    return _decode(response);
  }

  static Future<void> withdrawChangeRequest(String programId, String id) async {
    final response = await http.delete(
      _uri('/change-requests/$programId/$id'),
      headers: await _headers(),
    );
    _decode(response);
  }

  // { needsPickup, arrival, departure }
  static Future<Map<String, dynamic>> getMyTransport(String programId) async {
    final response = await http.get(
      _uri('/transport/$programId/my-transport'),
      headers: await _headers(),
    );
    return _decode(response);
  }

  static Future<void> setMyPickup(String programId, bool needsPickup) async {
    final response = await http.patch(
      _uri('/transport/$programId/my-pickup'),
      headers: await _headers(),
      body: jsonEncode({'needsPickup': needsPickup}),
    );
    _decode(response);
  }
}

/// 수양회를 만든 사람(또는 director)이라 계정을 지울 수 없을 때.
class AccountDeleteBlockedException implements Exception {
  final String reason;
  const AccountDeleteBlockedException(this.reason);
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// 담당자가 등록을 대신 만들 때의 409(084).
///
/// [kind] 가 'account' 면 그 이메일의 계정에 이미 등록이 있고, 'name' 이면
/// 같은 이름의 등록이 있다. [id] 는 그 등록이다 — 화면이 열어 보인다.
class RegistrationConflictException implements Exception {
  final String kind;
  final String id;
  final String message;
  const RegistrationConflictException(this.kind, this.id, this.message);
  @override
  String toString() => 'RegistrationConflictException($kind): $message';
}

// 서버 409: 같은 이름+시작일의 프로그램이 이미 존재
/// 등록자가 있는 수양회를 지우려 할 때. 이름을 그대로 입력해야 진행된다.
class ConfirmNameRequiredException implements Exception {
  final int registrationCount;
  final String message;
  ConfirmNameRequiredException(this.registrationCount, this.message);
  @override
  String toString() => message;
}

class DuplicateProgramException implements Exception {
  final String existingId;
  const DuplicateProgramException(this.existingId);

  @override
  String toString() => 'DuplicateProgramException: existingId=$existingId';
}
