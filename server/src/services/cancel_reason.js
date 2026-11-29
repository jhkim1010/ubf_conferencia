// 참석 취소 이유(076). DB 없이 시험할 수 있게 따로 둔다.
//
// 짧게 받는다. 담당자 명단의 한 칸과 텔레그램 한 줄에 보이는 글이다.
export function normalizeCancelReason(v) {
  if (typeof v !== 'string') return null;
  const t = v.trim().slice(0, 500);
  return t === '' ? null : t;
}

// 고르는 이유(082). 글 이유와 따로 둔다 — 글로는 셀 수 없다.
export const CANCEL_REASON_CODES = ['health', 'schedule', 'cost', 'visa', 'family', 'other'];

export function normalizeCancelReasonCode(v) {
  return typeof v === 'string' && CANCEL_REASON_CODES.includes(v) ? v : null;
}

// 기록 한 줄에 적을 "누가" 의 자리(082). 본인 · 만든 사람 · 공동 관리자 · director.
// DB 에서 본 사실들을 받아 정한다 — 순서가 곧 우선순위다.
export function cancelActorRole({ isSelf, isOwner, isCoAdmin }) {
  if (isSelf) return 'self';
  if (isOwner) return 'owner';
  if (isCoAdmin) return 'co_admin';
  return 'director';
}

// 환불 금액. 비우면 낸 돈 전부, 음수·숫자 아님은 거절(null).
export function normalizeRefundAmount(v, paid) {
  if (v === undefined || v === null || v === '') {
    const p = Number(paid);
    return Number.isFinite(p) && p > 0 ? Math.round(p * 100) / 100 : 0;
  }
  const n = Number(v);
  if (!Number.isFinite(n) || n < 0 || n > 100000000) return null;
  return Math.round(n * 100) / 100;
}
