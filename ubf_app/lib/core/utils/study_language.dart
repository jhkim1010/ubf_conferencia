/// 말씀 공부 언어(025·034)의 이름.
///
/// 언어 이름은 그 언어로 적는다 — 등록 화면과 같다. "Korean" 이라고 옮기면
/// 정작 그 언어로 공부할 사람이 못 알아본다.
String studyLanguageLabel(String? code) => switch (code) {
  'ko' => '한국어',
  'en' => 'English',
  'es' => 'Español',
  'pt' => 'Português',
  _ => '',
};

/// 여럿 고른 경우. 첫 번째가 주 언어이므로 순서를 지킨다.
String studyLanguagesLabel(dynamic codes) =>
    ((codes is List) ? codes : const [])
        .map((c) => studyLanguageLabel('$c'))
        .where((s) => s.isNotEmpty)
        .join(' · ');
