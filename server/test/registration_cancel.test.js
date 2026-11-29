import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  normalizeCancelReason,
  normalizeCancelReasonCode,
  cancelActorRole,
  normalizeRefundAmount,
} from '../src/services/cancel_reason.js';

test('취소 이유는 다듬어 받고, 비면 null 이다', () => {
  assert.equal(normalizeCancelReason('  비자가 안 나왔습니다 '), '비자가 안 나왔습니다');
  assert.equal(normalizeCancelReason('   '), null);
  assert.equal(normalizeCancelReason(undefined), null);
  assert.equal(normalizeCancelReason(42), null);
  assert.equal(normalizeCancelReason('x'.repeat(600)).length, 500);
});

test('고르는 이유는 정해 둔 것만 받는다(082)', () => {
  assert.equal(normalizeCancelReasonCode('visa'), 'visa');
  assert.equal(normalizeCancelReasonCode('VISA'), null);
  assert.equal(normalizeCancelReasonCode('drop table'), null);
  assert.equal(normalizeCancelReasonCode(undefined), null);
});

test('기록의 "누가" — 본인이 먼저, 다음이 만든 사람, 공동 관리자', () => {
  assert.equal(cancelActorRole({ isSelf: true, isOwner: true, isCoAdmin: false }), 'self');
  assert.equal(cancelActorRole({ isSelf: false, isOwner: true, isCoAdmin: true }), 'owner');
  assert.equal(cancelActorRole({ isSelf: false, isOwner: false, isCoAdmin: true }), 'co_admin');
  assert.equal(cancelActorRole({ isSelf: false, isOwner: false, isCoAdmin: false }), 'director');
});

test('환불 금액 — 비우면 낸 돈 전부, 잘못된 값은 거절', () => {
  assert.equal(normalizeRefundAmount(undefined, '450.00'), 450);
  assert.equal(normalizeRefundAmount('', null), 0);
  assert.equal(normalizeRefundAmount('120.555', 450), 120.56);
  assert.equal(normalizeRefundAmount(0, 450), 0);
  assert.equal(normalizeRefundAmount(-5, 450), null);
  assert.equal(normalizeRefundAmount('abc', 450), null);
});
