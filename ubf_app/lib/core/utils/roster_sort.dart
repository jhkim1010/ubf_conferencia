import '../constants/world_countries.dart';
import 'money.dart';
import 'payment_state.dart';

/// 명단 표를 칼럼으로 줄 세울 때 쓰는 값 (057)
///
/// **표에 적힌 글자가 아니라 원래 값으로 견준다.** 나이를 글자로 보면
/// "9" 가 "41" 보다 뒤로 가고, 담당자는 화면이 고장 났다고 여긴다.
///
/// 화면에서 빼 둔 이유는 눈으로만 확인할 수 없어서다. 여기 있으면
/// test/roster_sort_test.dart 가 대신 지킨다.

/// 표시할 이름. 세례명이 있으면 그것, 없으면 본명. 이미 표시 이름으로
/// 받은 줄(취소한 사람 명단의 name)은 그것. 셋 다 없으면 계정 이름.
///
/// **화면에 보이는 이름과 같은 것으로 견준다.** 세례명 칸에 '-' 만 적어
/// 둔 사람은 화면에 본명이 나오는데, 키가 '-' 였을 때 그 사람이 이름순
/// 맨 위에 섰다(2026-12). 글자·숫자가 하나도 없으면 세례명이 없는 것으로
/// 본다 — 명단 화면의 표시 규칙과 같다.
///
/// 대소문자와 악센트는 가리지 않는다. 'andrés' 와 'Andrés' 가 붙어 서고,
/// 'Ángel' 이 z 뒤로 밀리지 않게.
String rosterNameKey(Map<String, dynamic> r) {
  bool hasLetters(String s) =>
      s.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '').isNotEmpty;
  final bible = '${r['bible_name'] ?? ''}'.trim();
  final legal = '${r['real_name'] ?? ''}'.trim();
  final shown = '${r['name'] ?? ''}'.trim();
  final account = '${r['account_name'] ?? ''}'.trim();
  final name = hasLetters(bible)
      ? bible
      : legal.isNotEmpty
      ? legal
      : shown.isNotEmpty
      ? shown
      : account;
  return foldForSort(name);
}

const _accentFrom = 'àáâãäåāăąçćčďèéêëēęěìíîïīñńňòóôõöøōőùúûüūůűýÿźżž';
const _accentTo = 'aaaaaaaaacccdeeeeeeeiiiiinnnoooooooouuuuuuuyyzzz';

/// 줄 세우기용으로 소문자로 바꾸고 라틴 악센트를 뗀다.
String foldForSort(String s) {
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.runes) {
    final c = String.fromCharCode(ch);
    final i = _accentFrom.indexOf(c);
    out.write(i >= 0 ? _accentTo[i] : c);
  }
  return out.toString().trim();
}

/// 성별로 묶고 그 안에서 나이순.
///
/// 나이를 안 적은 사람은 맨 뒤로 보낸다 — 0으로 두면 갓난아기처럼 맨 앞에
/// 선다. 세 자리로 채워 글자로 견줘도 수처럼 서게 한다.
String rosterAgeKey(Map<String, dynamic> r) {
  final g = switch (r['gender']) {
    'M' => 'M',
    'F' => 'F',
    _ => '?',
  };
  final age = r['age'] is int
      ? r['age'] as int
      : int.tryParse('${r['age'] ?? ''}') ?? 0;
  final n = age > 0 ? age : 999;
  return '$g${n.toString().padLeft(3, '0')}';
}

/// 입금. **미납이 위로 온다** — 담당자가 이 칸을 누르는 까닭은 받을 돈을
/// 찾기 위해서다. 같은 상태면 낼 돈이 많은 쪽이 먼저.
String rosterPayKey(Map<String, dynamic> r) {
  final pay = (r['payment'] as Map?) ?? const {};
  final due = Money.parse(r['amount_due']) ?? 0;
  final st = payStateOf(
    due: due,
    paid: Money.parse(pay['amount']) ?? 0,
    status: pay['status'] as String?,
  );
  // 낼 돈이 많은 쪽을 앞으로 보내려고 뒤집는다.
  final inv = (999999 - due).clamp(0, 999999);
  return '${st.index}${inv.toStringAsFixed(2).padLeft(12, '0')}';
}

String rosterCountryKey(Map<String, dynamic> r) =>
    (WorldCountries.display(r['country'] as String?) ?? '').toLowerCase();

String rosterBranchKey(Map<String, dynamic> r) =>
    '${r['branch'] ?? ''}'.toLowerCase();

/// 전화번호. 숫자만 남겨 견준다 — "+54 9 11…" 과 "1130…" 이 적은 모양
/// 때문에 엉뚱한 자리에 서지 않게.
String rosterPhoneKey(Map<String, dynamic> r) =>
    '${r['phone'] ?? ''}'.replaceAll(RegExp(r'\D'), '');

/// 숙박비. 수로 서게 자릿수를 채운다. 낼 숙박비가 없으면 빈 값이다 —
/// 빈 값은 [compareRosterKeys] 가 맨 뒤로 보낸다.
String rosterHotelKey(Map<String, dynamic> r) {
  final cost = Money.parse(r['hotel_cost']) ?? 0;
  return cost > 0 ? cost.toStringAsFixed(2).padLeft(12, '0') : '';
}

/// 내보내는 파일의 줄 순서(2026-11): **국가 → 지부 → 이름**.
///
/// 화면에서는 담당자가 칸을 눌러 마음대로 세우지만, 파일은 인쇄해 나눠
/// 주거나 나라별로 잘라 보내는 데 쓴다. 그때 누가 받아도 같은 순서여야
/// 한다 — 지난번에 받은 파일과 줄을 맞춰 볼 수 있게. 빈 값은 맨 뒤.
int compareForExport(Map<String, dynamic> a, Map<String, dynamic> b) {
  for (final key in [rosterCountryKey, rosterBranchKey, rosterNameKey]) {
    final c = compareRosterKeys(key(a), key(b), ascending: true);
    if (c != 0) return c;
  }
  return 0;
}

/// [rows] 를 내보낼 순서로 세운 새 목록. 원래 목록은 건드리지 않는다.
List<Map<String, dynamic>> sortedForExport(
  Iterable<Map<String, dynamic>> rows,
) => [...rows]..sort(compareForExport);

/// 두 줄 세우기 값을 견준다.
///
/// **빈 값은 오름차순이든 내림차순이든 맨 뒤다.** 전화번호를 안 적은
/// 사람이 대부분이라, 빈 값을 그냥 견주면 오름차순일 때 빈 줄만 한 화면
/// 가득 나오고 정작 번호가 있는 사람은 아래로 밀린다.
int compareRosterKeys(String a, String b, {required bool ascending}) {
  if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
  final c = a.compareTo(b);
  return ascending ? c : -c;
}
