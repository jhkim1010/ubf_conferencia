// 담당자가 대신 만드는 등록 — 본문 다듬기와 이름 비교 (084)
//
// 느슨하면 이름 없는 등록이 생겨 명단에서 사라지고, 같은 사람이 두 번
// 세어진다. 빡빡하면 멀쩡한 이메일로 만들 수가 없다.

import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { planAdminRegistration, sameNameKey } from '../src/services/admin_registration_plan.js';

describe('planAdminRegistration', () => {
  test('이름이 없으면 만들지 않는다', () => {
    assert.equal(planAdminRegistration({}).error, '이름을 적어 주세요');
    assert.equal(planAdminRegistration({ profile: { realName: '   ' } }).error, '이름을 적어 주세요');
    assert.equal(planAdminRegistration(null).error, '이름을 적어 주세요');
  });

  test('이름과 기본 정보를 다듬어 돌려준다', () => {
    const p = planAdminRegistration({
      profile: { realName: '  Ana Kim ', bibleName: 'Ana', country: 'BR', gender: 'F', age: 38 },
    });
    assert.equal(p.error, undefined);
    assert.equal(p.set.real_name, 'Ana Kim');
    assert.equal(p.set.bible_name, 'Ana');
    assert.equal(p.set.country, 'BR');
    assert.equal(p.set.gender, 'F');
    assert.equal(p.set.age, 38);
    assert.equal(p.email, null);
    assert.equal(p.allowDuplicate, false);
  });

  test('잘못된 성별·나이는 막는다', () => {
    assert.ok(planAdminRegistration({ profile: { realName: 'A', gender: 'X' } }).error);
    assert.ok(planAdminRegistration({ profile: { realName: 'A', age: 200 } }).error);
  });

  test('이메일은 소문자로 다듬고, 꼴이 틀리면 막는다', () => {
    const ok = planAdminRegistration({ profile: { realName: 'A' }, email: ' Ana@Mail.COM ' });
    assert.equal(ok.email, 'ana@mail.com');
    assert.equal(
      planAdminRegistration({ profile: { realName: 'A' }, email: 'ana@' }).error,
      '이메일이 올바르지 않습니다',
    );
    // 빈칸은 "모름" 이다 — 오류가 아니다.
    assert.equal(planAdminRegistration({ profile: { realName: 'A' }, email: '  ' }).email, null);
  });

  test('같은 이름이어도 만들겠다고 하면 그대로 넘긴다', () => {
    assert.equal(
      planAdminRegistration({ profile: { realName: 'A' }, allowDuplicate: true }).allowDuplicate,
      true,
    );
    // 참 말고는 모두 "묻는다" 다.
    assert.equal(
      planAdminRegistration({ profile: { realName: 'A' }, allowDuplicate: 'yes' }).allowDuplicate,
      false,
    );
  });
});

describe('sameNameKey', () => {
  test('대소문자·앞뒤 공백·겹친 공백을 가리지 않는다', () => {
    assert.equal(sameNameKey('  Ron   WARD '), 'ron ward');
    assert.equal(sameNameKey('Ron Ward'), sameNameKey('ron  ward'));
    assert.equal(sameNameKey(null), '');
  });
});
