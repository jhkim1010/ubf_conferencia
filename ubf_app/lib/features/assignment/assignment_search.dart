import 'package:flutter_riverpod/flutter_riverpod.dart';

// 배정 화면의 이름 찾기 (2026-12).
//
// 숙소·말씀조 탭에서 이름을 치면 **그 사람이 든 방·조만** 남기고, 그 방·조의
// 사람은 모두 보인다. 사람을 옮기기 전에 "그 방에 지금 누가 있나" 를 함께
// 봐야 해서, 맞은 사람 하나만 남기지 않는다.

/// 찾는 말. 탭마다 따로 — 열쇠는 `programId:rooms` 꼴.
final assignmentSearchProvider = StateProvider.autoDispose
    .family<String, String>((ref, key) => '');

const _plain = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ñ': 'n', 'ç': 'c',
};

/// 비교용으로 고른다 — 소문자, 악센트 빼기, 앞뒤 공백 빼기.
///
/// 스페인어·포르투갈어 이름은 악센트를 빼고 치는 사람이 많다. "perez" 로
/// "Pérez" 가 안 나오면 없는 사람인 줄 안다.
String foldForSearch(String s) {
  final lower = s.trim().toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    out.write(_plain[ch] ?? ch);
  }
  return out.toString();
}

/// [query] 가 [names] 중 하나에 들어 있는가. [query] 는 이미 고른 것.
bool nameHits(Iterable<String> names, String query) =>
    query.isEmpty || names.any((n) => foldForSearch(n).contains(query));
