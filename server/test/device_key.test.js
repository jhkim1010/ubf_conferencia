import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  newSecret, hashSecret, secretMatches, expiryFrom, isExpired, cleanDeviceName, KEY_TTL_DAYS,
} from '../src/services/device_key.js';

test('열쇠는 매번 다르고 짐작할 만큼 짧지 않다', () => {
  const a = newSecret();
  const b = newSecret();
  assert.notEqual(a, b);
  assert.ok(a.length >= 40);
});

test('맞는 열쇠만 통과한다', () => {
  const s = newSecret();
  const h = hashSecret(s);
  assert.notEqual(h, s); // 원문을 저장하지 않는다
  assert.equal(secretMatches(s, h), true);
  assert.equal(secretMatches(newSecret(), h), false);
  assert.equal(secretMatches(s + 'x', h), false);
});

test('빈 값·형식이 틀린 값은 예외 없이 거절', () => {
  const h = hashSecret('abc');
  assert.equal(secretMatches('', h), false);
  assert.equal(secretMatches(undefined, h), false);
  assert.equal(secretMatches(123, h), false);
  assert.equal(secretMatches('abc', 'zz'), false);
  assert.equal(secretMatches('abc', null), false);
});

test('90일 뒤에 끝난다', () => {
  const now = new Date('2027-01-01T00:00:00Z');
  const exp = expiryFrom(now);
  assert.equal((exp - now) / 86400000, KEY_TTL_DAYS);
  assert.equal(isExpired(exp, now), false);
  assert.equal(isExpired(exp, new Date(exp.getTime() + 1)), true);
  assert.equal(isExpired(exp, exp), true);
  assert.equal(isExpired('2026-12-31T00:00:00Z', now), true);
  assert.equal(isExpired('엉터리', now), true);
});

test('기기 이름은 공백을 줄이고 길이를 자른다', () => {
  assert.equal(cleanDeviceName('  Ruth의   iPhone '), 'Ruth의 iPhone');
  assert.equal(cleanDeviceName(''), null);
  assert.equal(cleanDeviceName(null), null);
  assert.equal(cleanDeviceName('a'.repeat(200)).length, 80);
});
