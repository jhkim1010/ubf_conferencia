/// 수양회가 다가오면 참가자 홈이 스스로 바뀐다(2026-12).
///
/// 기준은 **수양회 시작일**이다 — 각자의 도착일이 아니다. 미리 도착하는
/// 사람에게 일주일 전부터 준비 화면을 띄우면 정작 등록을 고칠 길이 가려진다.
///
/// - 시작 2일 전 00:00부터 전날까지: [RetreatPhase.prep] (D-2, D-1)
/// - 시작일부터 마지막 날까지: [RetreatPhase.live]
/// - 시작 10일 전부터 끝난 뒤 3일까지 그 밖의 날: [RetreatPhase.travel] —
///   그날이 내 비행 날짜일 때만 도착·떠나는 날 카드를 띄운다. 미리 오는
///   사람, 하루 늦게 떠나는 사람이 있다.
/// - 그 밖: 지금의 홈 그대로
///
/// 날짜는 기기 시각으로 센다. 수양회에 와 있는 사람의 폰은 현지 시각이다.
enum RetreatPhase { travel, prep, live }

class RetreatWindow {
  const RetreatWindow(this.phase, this.days, this.start);

  final RetreatPhase phase;

  /// prep 이면 시작까지 남은 날(1·2), live 면 몇째 날(1부터), travel 이면 0.
  final int days;

  /// 시작일(시각 없음).
  final DateTime start;
}

/// 서버가 주는 날짜에서 앞 10글자(YYYY-MM-DD)만 읽는다.
///
/// DATE 칸은 JSON 에서 `2027-01-21T00:00:00.000Z` 꼴로 온다. 통째로 읽어
/// 기기 시간대로 바꾸면 서쪽 나라에서는 하루 앞당겨진다.
DateTime? dayOf(Object? raw) {
  final s = raw?.toString() ?? '';
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(s)) return null;
  return DateTime(
    int.parse(s.substring(0, 4)),
    int.parse(s.substring(5, 7)),
    int.parse(s.substring(8, 10)),
  );
}

RetreatWindow? retreatWindow({
  required Object? start,
  required Object? end,
  required DateTime now,
}) {
  final s = dayOf(start);
  if (s == null) return null;
  final e = dayOf(end) ?? s;
  final today = DateTime(now.year, now.month, now.day);
  // 날짜끼리의 차이. 서머타임이 낀 날에도 반올림하면 맞는다.
  int diff(DateTime a, DateTime b) => (a.difference(b).inHours / 24).round();

  final untilStart = diff(s, today);
  if (untilStart >= 1 && untilStart <= 2) {
    return RetreatWindow(RetreatPhase.prep, untilStart, s);
  }
  if (untilStart <= 0 && diff(e, today) >= 0) {
    return RetreatWindow(RetreatPhase.live, 1 - untilStart, s);
  }
  if (untilStart <= 10 && diff(e, today) >= -3) {
    return RetreatWindow(RetreatPhase.travel, 0, s);
  }
  return null;
}
