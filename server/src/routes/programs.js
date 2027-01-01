import { Router } from 'express';
import { translateField } from '../services/translate_api.js';
import { pickLanguage } from '../services/messages.js';
import { sql } from '../db.js';
import { recountRegistrationTotal, recountNamesakes, companionNamesOf } from '../services/registration_recount.js';
import {
  coveredCompanionIds,
  jointCompanionForeign,
  jointCompanionHeadcount,
  loadCoverMap,
} from '../services/companion_cover.js';
import { attachPlacements } from '../services/roster_placement.js';
import { fillSameFlightLater } from '../services/same_flight_fill.js';
import { noteAdminEdit } from '../services/edit_mail.js';
import { planTravelEdit } from '../services/travel_edit.js';
import { normalizeTourFlights, tourMovements } from '../services/tour_flights.js';
import { cleanProfile, planTours } from '../services/profile_edit.js';
import { planAdminRegistration, createAdminRegistration } from '../services/admin_registration.js';
import { listCompanions, saveCompanionList } from '../services/companion_save.js';
import { normalizeOptions } from '../services/option_media.js';
import { rolesOf, tallyRole, sortRoles } from '../services/service_roles.js';
import {
  contactsOf,
  contactsFromBody,
  legacyPair,
  normalizePaymentTiming,
  needsPaymentCard,
} from '../services/program_contacts.js';
import { normalizeRoutes, routesOf } from '../services/arrival_routes.js';

// 옵션 id 는 우리가 만든 uuid 만 받는다.
const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

// 예상 금액 한 칸. 빈 값·못 읽는 값은 null 이다 — 0 이 아니다.
// 0 은 "더 들 것이 없다", null 은 "아직 모른다" 이고, 둘을 같게 두면
// 모르는 것을 없는 것으로 알려 주게 된다(061).
// 몇 명이 모여야 투어가 열리는가(063). 못 읽으면 3 — 지금 쓰는 규칙이다.
// 0 이나 음수를 받으면 "언제나 열린다" 가 되어 규칙이 조용히 사라지므로
// 1 아래로는 내리지 않는다.
function minSignups(v) {
  const n = Number(String(v ?? '').trim());
  return Number.isFinite(n) && n >= 1 ? Math.min(Math.round(n), 999) : 3;
}

// 더한 항목들을 저장할 꼴로 다듬는다(062).
//
// **이름 없는 줄은 버린다.** 이름 없이 금액만 있으면 참가자가 무엇에 쓰는
// 돈인지 알 수 없다. 금액은 num() 과 같은 규칙 — 빈 값은 0 이 아니라 null.
function extraItems(v) {
  if (!Array.isArray(v)) return [];
  const out = [];
  for (const it of v) {
    const name = String(it?.name ?? '').trim();
    if (!name) continue;
    out.push({ name: name.slice(0, 80), cost: num(it?.cost) });
  }
  return out.slice(0, 20);
}

function num(v) {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) && n >= 0 ? n : null;
}
import {
  requireAuth,
  requireLeader,
  requireProgramAdmin,
  scopesFor,
  requireScope,
  SCOPES,
  EVERY_SCOPE,
} from '../middleware/auth.js';
import { isValidBotToken } from '../services/telegram.js';
import { cancelRegistration, restoreRegistration, markRefund } from '../services/registration_cancel.js';
import { normalizeCancelReasonCode, normalizeRefundAmount } from '../services/cancel_reason.js';

const router = Router();

// 참가비 금액 정리. 빈 문자열/잘못된 값은 NULL(= 그 등급 없음)로 본다.
// 음수는 DB 제약이 막지만 여기서 먼저 걸러 500 대신 400 을 돌려준다.
function parseFee(v) {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  if (!Number.isFinite(n) || n < 0) return NaN; // 호출부에서 400 처리
  return n;
}

// 어린이 참가비 구간 (073).
//
// 세 값이 함께 뜻을 이룬다 — 나이 구간과 그 구간이 내는 몫이다. 안 보내면
// null 을 돌려주고 호출부가 예전 값을 그대로 둔다.
//
// **거꾸로 적힌 구간은 400 이다.** DB 의 CHECK 가 막기는 하지만, 거기서
// 막히면 담당자는 "저장이 안 된다" 만 보게 된다. 여기서 걸러야 무엇이
// 잘못됐는지 말해 줄 수 있다.
function parseChildFee(body) {
  const ageOf = (v) => {
    if (v === null || v === undefined || v === '') return null;
    const n = Number(v);
    if (!Number.isFinite(n) || n < 0 || n >= 150) return NaN;
    return Math.trunc(n);
  };
  const minAge = ageOf(body?.feeChildAgeMin);
  const maxAge = ageOf(body?.feeChildAgeMax);

  let rate = null;
  const r = body?.feeChildRate;
  if (r !== null && r !== undefined && r !== '') {
    const n = Number(r);
    // 화면은 퍼센트로 묻고 비율로 보낸다. 1 을 넘으면 퍼센트를 그대로
    // 보낸 것이므로 받지 않는다 — 50 을 저장하면 어린이가 어른의 쉰 배를
    // 내게 된다.
    rate = Number.isFinite(n) && n >= 0 && n <= 1 ? n : NaN;
  }

  return { minAge, maxAge, rate };
}

/// 못 쓸 구간이면 까닭을 돌려준다. 쓸 만하면 null 이다.
///
/// [current] 는 고치기 전의 값이다. 한쪽만 보내 고칠 때 나머지 한쪽과
/// 견주어야 하기 때문이다 — 최소만 12 로 올렸는데 최대가 8 이면 막아야 한다.
function childFeeError(cf, current = {}) {
  if (Number.isNaN(cf.minAge) || Number.isNaN(cf.maxAge)) {
    return '어린이 나이는 0 이상 150 미만의 숫자여야 합니다';
  }
  if (Number.isNaN(cf.rate)) {
    return '어린이 참가비 비율은 0 과 1 사이여야 합니다 (0.5 = 절반)';
  }
  const lo = cf.minAge ?? current.fee_child_age_min;
  const hi = cf.maxAge ?? current.fee_child_age_max;
  if (lo !== null && lo !== undefined && hi !== null && hi !== undefined
      && Number(lo) > Number(hi)) {
    return '어린이 나이의 시작이 끝보다 클 수 없습니다';
  }
  return null;
}

// 통화 코드 정리. ISO 4217 대문자 세 글자만 받는다.
//
// 표시 기호가 아니라 코드를 저장한다. 기호를 저장하면 국가 표시명을 저장했다가
// 겪은 문제(019)를 그대로 반복하게 된다 — 같은 통화가 표기마다 달라진다.
function normalizeCurrency(v) {
  if (v === null || v === undefined || v === '') return null; // 안 보냈으면 유지
  const c = String(v).trim().toUpperCase();
  return /^[A-Z]{3}$/.test(c) ? c : NaN; // 호출부에서 400 처리
}

// 이 프로그램이 실제로 쓸 통화.
//
// **국제 수양회는 항상 USD 다.** 여러 나라에서 오는 참가자가 한 화면에서
// 서로 다른 통화를 보면 자기가 얼마를 내는지 비교할 수 없다. 지역 수양회는
// 참가자가 모두 같은 나라 사람이므로 그 나라 통화를 쓰는 편이 낫다.
//
// 클라이언트가 국제 수양회에 다른 통화를 보내와도 여기서 USD 로 돌린다 —
// 화면에서 막는 것만으로는 예전 앱이나 직접 호출을 막지 못한다.
function currencyFor(type, requested, current) {
  if (type === 'international') return 'USD';
  return requested ?? current ?? 'USD';
}


// 소수 인원 칸을 어떻게 할지(025). 관리자가 미리 정해 둔다 — 자동으로
// 처리하고 말면 왜 그렇게 배정됐는지 아무도 모른다.
function normalizeCohortPolicy(v) {
  if (v === null || v === undefined || v === '') return null; // 안 보냈으면 유지
  return ['absorb', 'merge', 'keep'].includes(v) ? v : NaN;   // 호출부에서 400
}

function normalizeMinTeamSize(v) {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isInteger(n) && n >= 1 && n <= 50 ? n : NaN;
}

// 텔레그램 봇 토큰 정리(029).
//   null  → 안 보냈다(기존 값 유지)
//   ''    → 비운다(기본 봇으로 되돌린다)
//   NaN   → 형식 오류 (호출부에서 400)
function normalizeBotToken(v) {
  if (v === null || v === undefined) return null;
  const t = String(v).trim();
  if (t === '') return '';
  return isValidBotToken(t) ? t : NaN;
}

// 숙박 등급 정리(028). 관리자가 "3성급 / 4성급 …" 처럼 정의한다.
//
// 할인 항목과 모양이 같아서 붙여 쓰고 싶지만, 금액 칸의 뜻이 다르다 —
// 할인은 깎는 금액이고 이쪽은 **1박 단가**다. 한 함수로 묶으면 어느 쪽
// 규칙을 고치는지 읽는 사람이 알 수 없어 따로 둔다.
function normalizeHotelOptions(raw) {
  if (!Array.isArray(raw)) return null; // 안 보냈으면 건드리지 않는다
  const seen = new Set();
  const out = [];
  raw.forEach((o, i) => {
    const labels = {};
    for (const lang of ['ko', 'en', 'es', 'pt']) {
      const v = String(o?.labels?.[lang] ?? '').trim();
      if (v) labels[lang] = v;
    }
    const label =
      String(o?.label ?? '').trim() || labels.en || labels.ko || labels.es || '';
    if (!label) return; // 어떤 언어로도 문구가 없으면 화면에 보여줄 것이 없다

    let key = String(o?.key ?? '').trim() || `h${i + 1}`;
    while (seen.has(key)) key = `${key}_`; // key 중복은 등록 참조를 망친다
    seen.add(key);

    // 단가를 못 적을 수도 있다(아직 협상 중). 그때는 null 로 두고 화면이
    // "금액 미정"이라고 말한다. 0 으로 적어 두면 공짜인 줄 안다.
    //
    // 단가는 **범위로 적을 수 있다(066)** — 방값이 날짜와 인원에 따라 갈리는
    // 곳이 많아서, 한 숫자로 적으면 둘 중 하나는 틀린다.
    //
    // `pricePerNight` 가 **낮은 쪽**이다. 예전 자료에는 이 칸 하나뿐이므로
    // 그대로 읽히고, 높은 쪽이 없으면 한 값으로 본다.
    //
    // **받는 돈은 언제나 낮은 쪽으로 센다.** 060·061 과 같은 이유다 —
    // 잘못 잡았을 때 덜 받는 쪽이 더 받는 쪽보다 낫다.
    const price = parseFee(o?.pricePerNight);
    const priceMax = parseFee(o?.pricePerNightMax);
    const lo = Number.isNaN(price) ? null : price;
    let hi = Number.isNaN(priceMax) ? null : priceMax;
    // 높은 쪽이 낮은 쪽보다 작거나 같으면 범위가 아니다. 뒤집힌 채로 두면
    // 화면이 "U$ 80 ~ 40" 을 적는다.
    if (hi === null || lo === null || hi <= lo) hi = null;
    out.push({
      key,
      label,
      labels,
      pricePerNight: lo,
      pricePerNightMax: hi,
    });
  });
  return out;
}

// 할인 항목 정리. 관리자가 "1일 참석 / 2일 참석 …" 처럼 정의한다.
// key 는 등록 레코드가 참조하므로 한 번 정해지면 바뀌면 안 된다.
// 클라이언트가 준 key 를 그대로 쓰고, 없을 때만 위치 기반으로 채운다.
function normalizeDiscountOptions(raw) {
  if (!Array.isArray(raw)) return null; // 안 보냈으면 건드리지 않는다
  const seen = new Set();
  const out = [];
  raw.forEach((o, i) => {
    // 문구는 언어별로 받는다. 한 줄만 적으면 다른 언어 사용자는 읽지 못한다.
    // label 은 기본값이자 번역이 없을 때의 대체값이다.
    const labels = {};
    for (const lang of ['ko', 'en', 'es', 'pt']) {
      const v = String(o?.labels?.[lang] ?? '').trim();
      if (v) labels[lang] = v;
    }
    // 예전 형태({label}) 도 그대로 받는다. 이미 저장된 항목이 있다.
    const label = String(o?.label ?? '').trim() || labels.en || labels.ko || labels.es || '';
    if (!label) return; // 어떤 언어로도 문구가 없으면 화면에 보여줄 것이 없다

    let key = String(o?.key ?? '').trim() || `d${i + 1}`;
    while (seen.has(key)) key = `${key}_`; // key 중복은 등록 참조를 망친다
    seen.add(key);
    const amount = parseFee(o?.amount);
    out.push({
      key,
      label,
      labels,
      amount: Number.isNaN(amount) ? null : amount,
    });
  });
  return out;
}


// 텔레그램 봇 토큰은 **어떤 응답에도 실어 보내지 않는다.**
//
// 토큰을 아는 사람은 그 봇으로 아무 메시지나 보낼 수 있다. 그런데 프로그램
// 조회(GET /programs/:id)는 참가자 누구나 부를 수 있는 경로라, SELECT p.* 로
// 그대로 내보내면 등록한 사람 전원에게 토큰이 넘어간다.
//
// 지우기만 하면 화면이 "설정했는지"를 알 수 없으므로 불리언 하나로 바꾼다.
function stripBotToken(program) {
  if (!program) return program;
  const { telegram_bot_token: token, ...rest } = program;
  return { ...rest, telegram_bot_configured: !!token };
}

// GET /programs/for-my-chapter — 우리 지부 지부장이 만든 수양회
//
// **이 경로는 반드시 /:id 보다 위에 있어야 한다.** 아래로 내려가면
// '/for-my-chapter' 가 프로그램 id 로 잡혀 UUID 파싱에서 깨진다 —
// 실제로 그렇게 두었다가 잡았다.
//
// 한 번이라도 등록한 적이 있으면 그 등록서에 나라와 지부가 적혀 있다.
// 그 지부의 지부장이 새 수양회를 만들면 UUID 를 몰라도 여기서 보인다.
//
// **모든 판단을 서버가 한다.** 앱이 "내 지부는 이것" 이라고 보내오게 하면,
// 아무 지부나 적어 남의 수양회 UUID 를 받아 갈 수 있다 — UUID 는 참가의
// 열쇠이므로 그것은 자물쇠를 없애는 것과 같다.
//
// 처음 오는 사람에게는 아무것도 안 나온다. 나라·지부를 알 방법이 없다.
// 그때는 UUID 가 유일한 길이고, 그것이 맞다.
router.get('/for-my-chapter', requireAuth, async (req, res) => {
  try {
    // 가장 최근 등록의 나라·지부. 지부는 화면에서 고른 UBF 챕터 이름이다.
    const [me] = await sql`
      SELECT country, branch
      FROM registrations
      WHERE user_id = ${req.user.userId}
        AND country IS NOT NULL AND btrim(COALESCE(branch, '')) <> ''
      ORDER BY updated_at DESC NULLS LAST
      LIMIT 1
    `;
    if (!me) return res.json([]);

    const rows = await sql`
      SELECT p.id, p.name, p.location, p.start_date, p.end_date,
             l.name AS leader_name
      FROM programs p
      JOIN leaders l ON l.id = p.leader_id
      WHERE p.is_active = true
        AND l.nation_iso = ${me.country}
        AND lower(btrim(l.chapter)) = lower(btrim(${me.branch}))
        -- 이미 등록한 수양회는 알릴 것이 없다.
        AND NOT EXISTS (
          SELECT 1 FROM registrations r
          WHERE r.program_id = p.id AND r.user_id = ${req.user.userId}
        )
        -- 끝난 수양회는 알리지 않는다. 종료일이 없으면 시작일로 본다.
        AND COALESCE(p.end_date, p.start_date, CURRENT_DATE) >= CURRENT_DATE
      ORDER BY p.start_date NULLS LAST, p.created_at DESC
    `;
    res.json(rows);
  } catch (err) {
    console.error('지부 수양회 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /programs/:id - 단일 프로그램 + 옵션 조회 (참가자용)
router.get('/:id', requireAuth, async (req, res) => {
  try {
    // 자기 계정으로도 등록한 동반자 줄은 빼고 센다 — 그 사람은 자기 등록으로
    // 이미 셌다(companion_cover.js). 안 빼면 투어 인원이 두 번 든다.
    const coveredIds = [...(await coveredCompanionIds(req.params.id))];
    const [program] = await sql`
      SELECT p.*,
        json_agg(
          json_build_object(
            'id', po.id,
            'name', po.name,
            'nameI18n', po.name_i18n,
            'description', po.description,
            'descriptionI18n', po.description_i18n,
            'cost', po.cost,
            'startDate', po.start_date,
            'endDate', po.end_date,
            'contactName', po.contact_name,
            'photoUrls', po.photo_urls,
            'capacity', po.capacity,
            'signupDeadline', po.signup_deadline,
            'includesLodging', po.includes_lodging,
            'includesMeals', po.includes_meals,
            'includesAirfare', po.includes_airfare,
            'estMealsCost', po.est_meals_cost,
            'estLodgingCost', po.est_lodging_cost,
            'estAirfareCost', po.est_airfare_cost,
            'extraItems', COALESCE(po.extra_items, '[]'::jsonb),
            'minSignups', po.min_signups,
            'brochureUrl', po.brochure_url,
            'planDocs', COALESCE(po.plan_docs, '[]'::jsonb),
            'videoUrl', po.video_url,
            -- 사람 수 — 함께 등록한 동반자도 센다(2026-12). 예전에는 대표자만
            -- 세어 참가자 카드는 23명, 담당자 화면은 25명이었다.
            'signupCount', (
              SELECT COALESCE(SUM(1 + (
                       SELECT COUNT(*) FROM companions c
                        WHERE c.registration_id = r.id
                          AND c.registers_separately = false
                          AND NOT (c.id = ANY(${coveredIds}::uuid[])))), 0)
              FROM registrations r
              WHERE r.program_id = p.id
                AND r.submitted = true
                AND r.cancelled_at IS NULL
                AND po.id = ANY(r.selected_options)
            )
          ) ORDER BY po.name
        ) FILTER (WHERE po.id IS NOT NULL) AS program_options
      FROM programs p
      LEFT JOIN program_options po ON po.program_id = p.id AND po.is_active = true
      WHERE p.id = ${req.params.id} AND p.is_active = true
      GROUP BY p.id
    `;

    if (!program) {
      return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });
    }

    // 연락처는 늘 목록으로 내보낸다(040). 이 기능이 생기기 전 수양회는
    // 005 의 두 컬럼에만 있으므로 읽을 때 만들어 준다.
    res.json({
      ...stripBotToken(program),
      contacts: contactsOf(program),
      // 도착 경로도 늘 목록으로 내보낸다(048). null 을 그대로 주면 화면마다
      // 따로 막아야 한다.
      arrival_routes: routesOf(program),
    });
  } catch (err) {
    console.error('프로그램 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /programs - 리더의 프로그램 목록
router.get('/', requireAuth, requireLeader, async (req, res) => {
  try {
    const programs = await sql`
      SELECT p.*,
        COUNT(r.id) AS registration_count,
        -- 국제 수양회는 "전체 (외국 n)" 으로 보여 준다. 개최국이 아닌 나라에서
        -- 오는 사람이다. 나라를 아직 안 적은 사람은 어느 쪽인지 모르므로
        -- 세지 않는다. 지역 수양회는 null — 화면이 괄호를 붙이지 않는다.
        CASE WHEN p.program_type = 'international' AND p.host_country IS NOT NULL
          THEN COUNT(r.id) FILTER (
            WHERE r.country IS NOT NULL AND r.country <> p.host_country
          )
        END AS foreign_count
      FROM programs p
      LEFT JOIN registrations r ON r.program_id = p.id
      -- is_active 를 빠뜨리면 삭제한 수양회가 목록에 그대로 남는다.
      -- 단일 조회(GET /programs/:id)는 처음부터 이 조건을 보고 있었다.
      --
      -- **공동 관리자도 자기 수양회를 봐야 한다(058).** 지금까지는 만든
      -- 사람(leader_id)만 봤다. 공동 관리자로 세워 둔 네 사람은 admin 이라
      -- 관리자 화면까지는 들어왔는데 목록이 비어 있어서, 들어와도 아무것도
      -- 할 수가 없었다. requireProgramAdmin 이 지키는 나머지 화면은 모두
      -- 열어 주고 있었으므로 여기만 어긋나 있었다.
      WHERE p.is_active = true
        AND (
          p.leader_id = ${req.user.leaderId}
          OR EXISTS (
            SELECT 1 FROM program_admins pa
            WHERE pa.program_id = p.id AND pa.user_id = ${req.user.userId}
          )
        )
      GROUP BY p.id
      ORDER BY p.created_at DESC
    `;

    res.json(programs.map(stripBotToken));
  } catch (err) {
    console.error('프로그램 목록 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /programs - 새 프로그램 생성 (리더 전용)
router.post('/', requireAuth, requireLeader, async (req, res) => {
  const {
    name, location, startDate, endDate, enabledSections, options,
    venueUrl, themeTitle, themeVerse, themeVerseI18n,
    nearestAirport, contact1Name, contact1Phone, contact2Name, contact2Phone,
    programType, hostCountry,
    feeBasic, feePremium, feeBasicDesc, feePremiumDesc, discountOptions,
    currency, smallCohortPolicy, minTeamSize, hotelOptions,
    telegramBotToken, telegramChatId,
  } = req.body;

  if (!name || !location) {
    return res.status(400).json({ error: '프로그램 이름과 장소는 필수입니다' });
  }

  const basic = parseFee(feeBasic);
  const premium = parseFee(feePremium);
  if (Number.isNaN(basic) || Number.isNaN(premium)) {
    return res.status(400).json({ error: '참가비는 0 이상의 숫자여야 합니다' });
  }
  // 어린이 참가비 구간(073). 안 보내면 DB 기본값(4~8살 절반)이 쓰인다.
  const childFee = parseChildFee(req.body);
  const childFeeMsg = childFeeError(childFee);
  if (childFeeMsg) return res.status(400).json({ error: childFeeMsg });

  const discounts = normalizeDiscountOptions(discountOptions) ?? [];
  const hotels = normalizeHotelOptions(hotelOptions) ?? [];

  const cur = normalizeCurrency(currency);
  if (Number.isNaN(cur)) {
    return res.status(400).json({ error: '통화는 ISO 4217 코드(대문자 세 글자)여야 합니다' });
  }


  // 수양회 전용 텔레그램 봇(029). 안 적으면 서버 기본 봇을 쓴다.
  //
  // 형식만 본다. 붙여넣다 잘린 값을 그대로 저장하면 알림이 조용히 안 가고,
  // 담당자는 그 사실을 몇 주 뒤 "왜 알림이 안 와요"로 알게 된다.
  const botToken = normalizeBotToken(telegramBotToken);
  if (Number.isNaN(botToken)) {
    return res.status(400).json({
      error: '텔레그램 봇 토큰 형식이 올바르지 않습니다 (예: 123456789:AA...)',
    });
  }

  const cohortPolicy = normalizeCohortPolicy(smallCohortPolicy);
  const teamMin = normalizeMinTeamSize(minTeamSize);
  if (Number.isNaN(cohortPolicy) || Number.isNaN(teamMin)) {
    return res.status(400).json({ error: '소수 인원 방침이 올바르지 않습니다' });
  }

  try {
    // 현장 대표 연락처(040). 새 앱은 contacts 목록을, 옛 앱은 두 명분
    // 네 칸을 보낸다. 앞의 두 명은 옛 컬럼에도 함께 적는다 — 옛 앱이 깔린
    // 기기가 아직 그 컬럼을 읽는다.
    const contactList = contactsFromBody(req.body) ?? [];
    const newContacts = legacyPair(contactList);

    // 도착 경로(048). 가까운 공항 외에 올 수 있는 길.
    const routeList = normalizeRoutes(req.body?.arrivalRoutes);

    // 중복 체크: 같은 리더가 같은 이름+시작일 프로그램을 이미 만든 경우
    const [existing] = await sql`
      SELECT id FROM programs
      WHERE leader_id = ${req.user.leaderId}
        AND name = ${name}
        AND start_date = ${startDate ?? null}
        AND is_active = true
      LIMIT 1
    `;
    if (existing) {
      return res.status(409).json({
        error: '동일한 이름과 시작일의 프로그램이 이미 존재합니다',
        existingId: existing.id,
      });
    }

    const type = programType === 'local' ? 'local' : 'international';
    const sections = enabledSections ?? {
      personal_info: true,
      arrival_flight: type === 'international',
      departure_flight: type === 'international',
      food_requirements: true,
      special_programs: type === 'international',
      roommate: true,
    };

    // 프로그램 생성 (UUID는 DB에서 자동 생성)
    const [program] = await sql`
      INSERT INTO programs (
        name, location, venue_url, theme_title, theme_verse,
        leader_id, start_date, end_date, enabled_sections,
        nearest_airport, contact1_name, contact1_phone, contact2_name, contact2_phone,
        contacts, arrival_routes, fee_payment, tour_payment,
        program_type, host_country,
        fee_basic, fee_premium, fee_basic_desc, fee_premium_desc, discount_options,
        fee_child_age_min, fee_child_age_max, fee_child_rate,
        currency, small_cohort_policy, min_team_size, hotel_options,
        telegram_bot_token, telegram_chat_id
      )
      VALUES (
        ${name},
        ${location},
        ${venueUrl ?? null},
        ${themeTitle ?? null},
        ${themeVerse ?? null},
        ${req.user.leaderId},
        ${startDate ?? null},
        ${endDate ?? null},
        ${JSON.stringify(sections)},
        ${nearestAirport ?? null},
        ${newContacts.contact1Name},
        ${newContacts.contact1Phone},
        ${newContacts.contact2Name},
        ${newContacts.contact2Phone},
        ${JSON.stringify(contactList ?? [])}::jsonb,
        ${JSON.stringify(routeList)}::jsonb,
        ${normalizePaymentTiming(req.body?.feePayment)},
        ${normalizePaymentTiming(req.body?.tourPayment)},
        ${type},
        ${hostCountry ?? null},
        ${basic},
        ${premium},
        ${feeBasicDesc ?? null},
        ${feePremiumDesc ?? null},
        ${JSON.stringify(discounts)},
        -- 073. 안 보내면 DB 기본값(4~8살 절반)으로 둔다.
        ${childFee.minAge ?? 4},
        ${childFee.maxAge ?? 8},
        ${childFee.rate ?? 0.5},
        ${currencyFor(type, cur, null)},
        ${cohortPolicy ?? 'keep'},
        ${teamMin ?? 5},
        ${JSON.stringify(hotels)},
        ${botToken || null},
        ${telegramChatId?.toString().trim() || null}
      )
      RETURNING id
    `;

    // 사진·계획서 주소는 담당자 브라우저에서 온 값이다. 참가자 화면이
    // 그대로 열기 때문에 저장 전에 한 번 거른다(option_media.js).
    const options2 = normalizeOptions(options);

    // 옵션 일괄 삽입
    if (Array.isArray(options2) && options2.length > 0) {
      await sql`
        INSERT INTO program_options (program_id, name, description, cost, start_date, end_date, contact_name, photo_urls, capacity, signup_deadline, brochure_url, video_url, plan_docs, includes_lodging, includes_meals, includes_airfare, est_meals_cost, est_lodging_cost, est_airfare_cost, extra_items, min_signups)
        SELECT
          ${program.id},
          o->>'name',
          o->>'description',
          (o->>'cost')::numeric,
          NULLIF(o->>'startDate', '')::date,
          NULLIF(o->>'endDate', '')::date,
          o->>'contactName',
          COALESCE((SELECT array_agg(v) FROM json_array_elements_text(o->'photoUrls') AS v), '{}'),
          NULLIF(o->>'capacity', '')::integer,
          NULLIF(o->>'signupDeadline', '')::timestamptz,
          NULLIF(o->>'brochureUrl', ''),
          NULLIF(o->>'videoUrl', ''),
          COALESCE(o->'planDocs', '[]'::json)::jsonb,
          -- 이 투어 값에 잠자리가 들어 있는가(060). 안 보내면 들어 있는
          -- 것으로 본다 — 더 받는 것보다 덜 받는 편이 낫다.
          COALESCE((o->>'includesLodging')::boolean, true),
          -- 밥값·항공권도 같은 규칙이다(061).
          COALESCE((o->>'includesMeals')::boolean, true),
          COALESCE((o->>'includesAirfare')::boolean, true),
          -- 빈 문자열은 0 이 아니라 "아직 모른다" 다.
          NULLIF(o->>'estMealsCost', '')::numeric,
          NULLIF(o->>'estLodgingCost', '')::numeric,
          NULLIF(o->>'estAirfareCost', '')::numeric,
          -- 담당자가 이름 붙여 더한 항목들(062).
          COALESCE(o->'extraItems', '[]'::json)::jsonb,
          -- 몇 명이 모여야 열리는가(063). 안 보내면 3.
          COALESCE(NULLIF(o->>'minSignups', '')::integer, 3)
        FROM json_array_elements(${JSON.stringify(options2)}::json) AS o
      `;
    }

    console.log(`[PROGRAM] 생성 | programId=${program.id} name="${name}" location="${location}" leaderId=${req.user.leaderId} email=${req.user.email}`);
    res.status(201).json({ id: program.id });
  } catch (err) {
    console.error('프로그램 생성 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// PATCH /programs/:id - 프로그램 설정 수정 (소유 리더만)
// 만든 사람만이 아니라 **전부 맡은 공동 관리자**도 고친다. 예전에는
// leader_id 로 만든 사람만 받아서, 공동 관리자가 설정 화면에서 저장을
// 누르면 "권한 없음" 이 났다 — 같은 화면을 보는데 저장만 안 됐다.
router.patch(
  '/:id',
  requireAuth,
  requireProgramAdmin,
  requireScope(EVERY_SCOPE),
  async (req, res) => {
  const {
    name, location, startDate, endDate, enabledSections,
    venueUrl, themeTitle, themeVerse, themeVerseI18n,
    nearestAirport, contact1Name, contact1Phone, contact2Name, contact2Phone,
    programType, options, hostCountry,
    feeBasic, feePremium, feeBasicDesc, feePremiumDesc, discountOptions,
    currency, hotelOptions, telegramBotToken, telegramChatId,
  } = req.body;

  const patchCurrency = normalizeCurrency(currency);
  if (Number.isNaN(patchCurrency)) {
    return res.status(400).json({ error: '통화는 ISO 4217 코드(대문자 세 글자)여야 합니다' });
  }

  const patchPolicy  = normalizeCohortPolicy(req.body.smallCohortPolicy);
  const patchTeamMin = normalizeMinTeamSize(req.body.minTeamSize);
  if (Number.isNaN(patchPolicy) || Number.isNaN(patchTeamMin)) {
    return res.status(400).json({ error: '소수 인원 방침이 올바르지 않습니다' });
  }

  const basic = parseFee(feeBasic);
  const premium = parseFee(feePremium);
  if (Number.isNaN(basic) || Number.isNaN(premium)) {
    return res.status(400).json({ error: '참가비는 0 이상의 숫자여야 합니다' });
  }
  // 어린이 참가비 구간(073). 값 하나하나가 쓸 만한지는 여기서 보고,
  // 시작이 끝보다 큰지는 기존 값을 읽은 뒤에 본다 — 한쪽만 고치는 호출이
  // 있기 때문이다.
  const patchChildFee = parseChildFee(req.body);
  const childFeeMsg = childFeeError({ ...patchChildFee, minAge: null, maxAge: null });
  if (childFeeMsg) return res.status(400).json({ error: childFeeMsg });
  if (Number.isNaN(patchChildFee.minAge) || Number.isNaN(patchChildFee.maxAge)) {
    return res.status(400).json({ error: '어린이 나이는 0 이상 150 미만의 숫자여야 합니다' });
  }

  const discounts = normalizeDiscountOptions(discountOptions);
  // 안 보냈으면 null 이 되고 아래에서 기존 값을 그대로 쓴다. 숙박 등급만
  // 고치려는 호출이 참가비를 지우지 않는 것과 같은 규칙이다.
  const hotels = normalizeHotelOptions(hotelOptions);
  const patchBotToken = normalizeBotToken(telegramBotToken);
  if (Number.isNaN(patchBotToken)) {
    return res.status(400).json({
      error: '텔레그램 봇 토큰 형식이 올바르지 않습니다 (예: 123456789:AA...)',
    });
  }

  // 현장 대표 연락처(040). 본문에 없으면 null 이고, 그러면 손대지 않는다.
  const contactList2 = contactsFromBody(req.body);
  const patchContacts = contactList2 === null
    ? null
    : { list: contactList2, pair: legacyPair(contactList2) };

  // 도착 경로(048). 연락처와 같은 규칙 — 본문에 없으면 그대로 둔다.
  // 공항 하나만 고치는 저장이 애써 적어 둔 경로 목록을 지우면 안 된다.

  // 본문에 없는 키는 건드리지 않는다. 참가비만 고치려는 호출이 할인 항목을
  // 지워버리면 안 된다. (기존 필드들은 덮어쓰기 방식이라 이 규칙이 없다.)
  const has = (k) => Object.prototype.hasOwnProperty.call(req.body, k);

  try {
    // 소유권 + 시작일 확인
    const [program] = await sql`
      SELECT id, program_type, start_date, currency,
             small_cohort_policy, min_team_size,
             fee_basic, fee_premium, fee_basic_desc, fee_premium_desc, discount_options,
             fee_child_age_min, fee_child_age_max, fee_child_rate,
             hotel_options,
             theme_title, theme_title_i18n,
             fee_basic_desc_i18n, fee_premium_desc_i18n
      FROM programs
      WHERE id = ${req.params.id} AND is_active = true
    `;
    if (!program) return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });

    // 한쪽만 고치는 호출이 구간을 거꾸로 만들 수 있다(073) — 최소만 12 로
    // 올렸는데 기존 최대가 8 인 경우다. 기존 값과 견주어 막는다.
    const crossMsg = childFeeError(patchChildFee, program);
    if (crossMsg) return res.status(400).json({ error: crossMsg });

    // 국제 수양회는 시작일 이후 투어 옵션 수정 불가
    if (
      program.program_type === 'international' &&
      program.start_date &&
      new Date(program.start_date) <= new Date() &&
      Array.isArray(options)
    ) {
      return res.status(423).json({ error: '수양회가 시작된 후에는 투어 옵션을 수정할 수 없습니다' });
    }

    const type = programType === 'local' ? 'local' : 'international';

    // 말씀 제목을 네 언어로(071). 글이 그대로면 번역기를 안 부른다 —
    // 수양회 설정은 다른 것을 고치려고도 저장하는데, 그때마다 같은 글을
    // 다시 옮기면 호출만 쌓인다.
    const lang = pickLanguage(req.headers['accept-language']);
    const themeTitleI18n = await translateField({
      text: themeTitle,
      previousText: program.theme_title,
      previousI18n: program.theme_title_i18n,
      sourceLang: lang,
    });

    // 등급 설명도 옮긴다(072). 값에 무엇이 들어 있는지가 여기 적히고,
    // 못 읽으면 나중에 "그럼 밥값은?" 이 된다.
    const feeBasicDescI18n = await translateField({
      text: feeBasicDesc,
      previousText: program.fee_basic_desc,
      previousI18n: program.fee_basic_desc_i18n,
      sourceLang: lang,
    });
    const feePremiumDescI18n = await translateField({
      text: feePremiumDesc,
      previousText: program.fee_premium_desc,
      previousI18n: program.fee_premium_desc_i18n,
      sourceLang: lang,
    });

    await sql`
      UPDATE programs SET
        name             = COALESCE(${name ?? null}, name),
        location         = COALESCE(${location ?? null}, location),
        -- 장소 홈페이지(065). location 과 달리 COALESCE 를 쓰지 않는다 —
        -- 지우는 것도 뜻이 있고, 지울 길이 없으면 잘못 적은 주소가 영영 남는다.
        venue_url        = ${venueUrl ?? null},
        -- 말씀 제목과 본문(067). venue_url 과 같이 COALESCE 를 안 쓴다 —
        -- 지우는 것도 뜻이 있다.
        theme_title      = ${themeTitle ?? null},
        theme_verse      = ${themeVerse ?? null},
        -- 말씀 제목은 기계가 옮긴다(071). 글이 그대로면 옮겨 둔 것을 쓴다.
        theme_title_i18n = ${themeTitleI18n ? JSON.stringify(themeTitleI18n) : null}::jsonb,
        -- 성경 본문은 담당자가 언어별로 직접 적는다. 기계에 맡기면
        -- "1Pedro 5:2a" 가 엉뚱해진다.
        theme_verse_i18n = ${themeVerseI18n ? JSON.stringify(themeVerseI18n) : null}::jsonb,
        fee_basic_desc_i18n = ${feeBasicDescI18n ? JSON.stringify(feeBasicDescI18n) : null}::jsonb,
        fee_premium_desc_i18n = ${feePremiumDescI18n ? JSON.stringify(feePremiumDescI18n) : null}::jsonb,
        start_date       = ${startDate ?? null},
        end_date         = ${endDate ?? null},
        enabled_sections = COALESCE(${enabledSections ? JSON.stringify(enabledSections) : null}::jsonb, enabled_sections),
        nearest_airport  = ${nearestAirport ?? null},
        -- 연락처를 건드리지 않는 저장(예: 참가비만 고치기)이 목록을
        -- 지워 버리면 안 된다. 본문에 없으면 그대로 둔다.
        contact1_name    = ${patchContacts ? patchContacts.pair.contact1Name : null},
        contact1_phone   = ${patchContacts ? patchContacts.pair.contact1Phone : null},
        contact2_name    = ${patchContacts ? patchContacts.pair.contact2Name : null},
        contact2_phone   = ${patchContacts ? patchContacts.pair.contact2Phone : null},
        contacts         = CASE
          WHEN ${patchContacts === null} THEN contacts
          ELSE ${JSON.stringify(patchContacts?.list ?? [])}::jsonb
        END,
        arrival_routes   = CASE
          WHEN ${!Object.prototype.hasOwnProperty.call(req.body, 'arrivalRoutes')}
            THEN arrival_routes
          ELSE ${JSON.stringify(normalizeRoutes(req.body?.arrivalRoutes))}::jsonb
        END,
        -- 참가비만 고치는 저장이 입금 시점을 되돌리면 안 된다.
        fee_payment      = CASE
          WHEN ${!has('feePayment')} THEN fee_payment
          ELSE ${normalizePaymentTiming(req.body?.feePayment)}
        END,
        tour_payment     = CASE
          WHEN ${!has('tourPayment')} THEN tour_payment
          ELSE ${normalizePaymentTiming(req.body?.tourPayment)}
        END,
        program_type     = ${type},
        host_country     = ${hostCountry ?? null},
        fee_basic        = ${has('feeBasic') ? basic : program.fee_basic},
        fee_premium      = ${has('feePremium') ? premium : program.fee_premium},
        fee_basic_desc   = ${has('feeBasicDesc') ? (feeBasicDesc ?? null) : program.fee_basic_desc},
        fee_premium_desc = ${has('feePremiumDesc') ? (feePremiumDesc ?? null) : program.fee_premium_desc},
        discount_options = ${JSON.stringify(discounts ?? program.discount_options ?? [])}::jsonb,
        -- 073. 안 보낸 칸은 그대로 둔다.
        fee_child_age_min = ${patchChildFee.minAge ?? program.fee_child_age_min},
        fee_child_age_max = ${patchChildFee.maxAge ?? program.fee_child_age_max},
        fee_child_rate    = ${patchChildFee.rate ?? program.fee_child_rate},
        currency         = ${currencyFor(type, patchCurrency, program.currency)},
        small_cohort_policy = ${patchPolicy ?? program.small_cohort_policy ?? 'keep'},
        min_team_size       = ${patchTeamMin ?? program.min_team_size ?? 5},
        hotel_options       = ${JSON.stringify(hotels ?? program.hotel_options ?? [])}::jsonb,
        -- 안 보냈으면 그대로 둔다. 화면이 토큰을 못 읽으므로(응답에 없다)
        -- 다른 항목만 고치려는 저장이 매번 토큰을 지워 버리면 안 된다.
        telegram_bot_token  = CASE
          WHEN ${patchBotToken === null} THEN telegram_bot_token
          WHEN ${patchBotToken === ''}   THEN NULL
          ELSE ${patchBotToken || null}
        END,
        telegram_chat_id    = CASE
          WHEN ${telegramChatId === undefined} THEN telegram_chat_id
          ELSE ${telegramChatId?.toString().trim() || null}
        END
      WHERE id = ${req.params.id}
    `;

    // 옵션 저장.
    //
    // 예전에는 전부 비활성화하고 새로 넣었다. 그러면 저장할 때마다 옵션의
    // id 가 바뀌고, **이미 신청한 사람의 selected_options 는 죽은 id 를
    // 가리키게 된다.** 그 선택은 투어 화면에서 사라지는데 대시보드 카드에는
    // 남아, 카드는 4명인데 안에는 2명이 됐다. 운영에서 실제로 그랬다.
    //
    // 이제 id 를 그대로 둔다 — 있는 것은 고치고, 새 것만 넣고, 빠진 것만
    // 내린다.
    const options2 = normalizeOptions(options);
    if (Array.isArray(options2)) {
      // 투어 이름과 설명을 네 언어로(071).
      //
      // 옛 값을 먼저 읽어 비교한다 — 안 바뀐 글을 저장할 때마다 다시
      // 옮기면 호출만 쌓인다. 담당자는 정원 하나 고치려고도 저장한다.
      const prevRows = await sql`
        SELECT id, name, description, name_i18n, description_i18n
          FROM program_options WHERE program_id = ${req.params.id}
      `;
      const prev = new Map(prevRows.map((r) => [r.id, r]));
      for (const o of options2) {
        const was = prev.get(o.id) ?? {};
        o.nameI18n = await translateField({
          text: o.name,
          previousText: was.name,
          previousI18n: was.name_i18n,
          sourceLang: lang,
        });
        o.descriptionI18n = await translateField({
          text: o.description,
          previousText: was.description,
          previousI18n: was.description_i18n,
          sourceLang: lang,
        });
      }

      const keep = options2
        .map((o) => o?.id)
        .filter((v) => typeof v === 'string' && UUID_RE.test(v));

      await sql.transaction(async (client) => {
        // 화면에서 지운 것만 내린다.
        await client.query(
          `UPDATE program_options SET is_active = false
           WHERE program_id = $1 AND NOT (id = ANY($2::uuid[]))`,
          [req.params.id, keep],
        );

        for (const o of options2) {
          const vals = [
            req.params.id,
            o.name ?? null,
            o.description ?? null,
            o.cost ?? 0,
            o.startDate || null,
            o.endDate || null,
            o.contactName ?? null,
            o.photoUrls ?? [],
            o.capacity ?? null,
            o.signupDeadline || null,
            o.brochureUrl || null,
            o.videoUrl || null,
            JSON.stringify(o.planDocs ?? []),
            // 안 보내면 숙박이 들어 있는 것으로 본다(060). 밥값·항공권도 같다(061).
            o.includesLodging !== false,
            o.includesMeals !== false,
            o.includesAirfare !== false,
            // 빈 값은 0 이 아니라 null 이다 — 0 으로 두면 더 들 것이 없다는
            // 뜻이 되어, 참가자가 돈을 안 챙겨 온다.
            num(o.estMealsCost),
            num(o.estLodgingCost),
            num(o.estAirfareCost),
            JSON.stringify(extraItems(o.extraItems)),
            minSignups(o.minSignups),
            o.nameI18n ? JSON.stringify(o.nameI18n) : null,
            o.descriptionI18n ? JSON.stringify(o.descriptionI18n) : null,
          ];
          const hasId = typeof o.id === 'string' && UUID_RE.test(o.id);
          if (hasId) {
            const r = await client.query(
              `UPDATE program_options SET
                 name = $2, description = $3, cost = $4,
                 start_date = $5, end_date = $6, contact_name = $7,
                 photo_urls = $8, capacity = $9, signup_deadline = $10,
                 brochure_url = $11, video_url = $12, plan_docs = $13::jsonb,
                 includes_lodging = $14, includes_meals = $15,
                 includes_airfare = $16, est_meals_cost = $17,
                 est_lodging_cost = $18, est_airfare_cost = $19,
                 extra_items = $20::jsonb, min_signups = $21,
                 name_i18n = $22::jsonb, description_i18n = $23::jsonb,
                 is_active = true
               WHERE id = $24 AND program_id = $1`,
              [...vals, o.id],
            );
            if (r.rowCount > 0) continue;
            // 남의 수양회 id 를 보냈거나 이미 지워진 것. 새로 넣는다.
          }
          await client.query(
            `INSERT INTO program_options
               (program_id, name, description, cost, start_date, end_date,
                contact_name, photo_urls, capacity, signup_deadline,
                brochure_url, video_url, plan_docs, includes_lodging,
                includes_meals, includes_airfare,
                est_meals_cost, est_lodging_cost, est_airfare_cost,
                extra_items, min_signups, name_i18n, description_i18n)
             VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13::jsonb,$14,
                     $15,$16,$17,$18,$19,$20::jsonb,$21,$22::jsonb,$23::jsonb)`,
            vals,
          );
        }
      });
    }

    // 어린이 참가비 구간을 고쳤으면 이미 등록한 집의 낼 돈도 따라 고친다(073).
    // 등록 라우트는 저장할 때만 세므로, 여기를 안 거치면 "9살부터 전액" 으로
    // 바꿔도 먼저 등록한 집은 예전 금액 그대로 명단에 남는다.
    //
    // 따로 등록하지 않는 동반자가 있는 등록만 센다 — 나머지는 바뀔 것이 없다.
    const childFeeChanged =
      (patchChildFee.minAge ?? null) !== null &&
        patchChildFee.minAge !== Number(program.fee_child_age_min) ||
      (patchChildFee.maxAge ?? null) !== null &&
        patchChildFee.maxAge !== Number(program.fee_child_age_max) ||
      (patchChildFee.rate ?? null) !== null &&
        patchChildFee.rate !== Number(program.fee_child_rate);
    if (childFeeChanged) {
      const regs = await sql`
        SELECT DISTINCT r.id FROM registrations r
          JOIN companions c ON c.registration_id = r.id
         WHERE r.program_id = ${req.params.id}
           AND c.registers_separately = false
      `;
      for (const r of regs) {
        try {
          await recountRegistrationTotal(r.id);
        } catch (err) {
          // 한 집이 실패해도 수양회 저장은 이미 끝났다. 나머지는 계속 센다.
          console.error(`어린이 참가비 재계산 실패 | registrationId=${r.id}`, err);
        }
      }
    }

    console.log(`[PROGRAM] 수정 | programId=${req.params.id} leaderId=${req.user.leaderId} email=${req.user.email}`);
    res.json({ ok: true });
  } catch (err) {
    console.error('프로그램 수정 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
  },
);

// DELETE /programs/:id - 수양회 삭제 (소유 리더만)
//
// **행을 지우지 않고 is_active=false 로 둔다.** 등록·배정·배차·결제가 이 행을
// 참조하고 있어 실제로 지우면 그 기록이 통째로 사라진다. 잘못 눌렀을 때
// 되돌릴 방법도 없어진다. 조회 경로는 이미 전부 is_active 를 보고 있다.
//
// 등록자가 있으면 확인 문구(수양회 이름)를 요구한다. 확인 없이 지울 수 있으면
// 손이 미끄러진 한 번으로 수백 명의 등록이 화면에서 사라진다.
router.delete('/:id', requireAuth, requireLeader, async (req, res) => {
  try {
    const [program] = await sql`
      SELECT id, name FROM programs
      WHERE id = ${req.params.id} AND leader_id = ${req.user.leaderId} AND is_active = true
    `;
    if (!program) return res.status(403).json({ error: '권한 없음' });

    const [{ n }] = await sql`
      SELECT COUNT(*)::int AS n FROM registrations WHERE program_id = ${req.params.id}
    `;

    // 등록자가 있으면 이름을 그대로 입력해야 한다.
    if (n > 0 && String(req.body?.confirmName ?? '').trim() !== program.name) {
      return res.status(428).json({
        error: '등록자가 있는 수양회입니다. 삭제하려면 수양회 이름을 입력하십시오',
        registrationCount: n,
        requiresConfirmName: true,
      });
    }

    await sql`UPDATE programs SET is_active = false WHERE id = ${req.params.id}`;

    console.log(`[PROGRAM] 삭제 | programId=${req.params.id} name="${program.name}" registrations=${n} leaderId=${req.user.leaderId} email=${req.user.email}`);
    res.json({ ok: true, registrationCount: n });
  } catch (err) {
    console.error('수양회 삭제 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /programs/:id/stats - 대시보드 통계 (리더 전용)
router.get('/:id/stats', requireAuth, requireProgramAdmin, requireScope(...SCOPES), async (req, res) => {
  try {
    // 자기 계정으로도 등록한 동반자 줄은 빼고 센다 — 그 사람은 자기 등록으로
    // 이미 셌다(companion_cover.js). 안 빼면 투어 인원이 두 번 든다.
    const coveredIds = [...(await coveredCompanionIds(req.params.id))];
    // 권한은 requireProgramAdmin 이 이미 봤다(만든 사람 · 공동 관리자 ·
    // director). 여기서 leader_id 로 다시 좁히면 공동 관리자가 막힌다.
    const [program] = await sql`
      SELECT id FROM programs WHERE id = ${req.params.id} AND is_active = true
    `;
    if (!program) return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });

    const [stats] = await sql`
      SELECT
        p.id AS program_id,
        p.name AS program_name,
        COUNT(r.id) AS total_registrations,
        -- 국제 수양회만 "전체 (외국 n)" 으로 보여 준다(목록과 같은 규칙).
        -- 입금 줄과 조인돼 한 사람이 여러 줄일 수 있어 DISTINCT 로 센다.
        CASE WHEN p.program_type = 'international' AND p.host_country IS NOT NULL
          THEN COUNT(DISTINCT r.id) FILTER (
            WHERE r.country IS NOT NULL AND r.country <> p.host_country
          )
        END AS foreign_registrations,
        COUNT(r.id) FILTER (WHERE r.submitted = true) AS submitted_count,
        -- 투어를 하나라도 신청한 사람. 신청 건수가 아니라 사람 수다 —
        -- 카드가 "n명" 이라고 말하기 때문이다.
        --
        -- **살아 있는 옵션만 센다.** 예전에는 저장할 때마다 옵션 id 가 바뀌어
        -- 죽은 id 를 가리키는 선택이 남았는데, 그것까지 세는 바람에 카드는
        -- 4명인데 투어 화면에는 2명이었다.
        --
        -- 함께 등록한 동반자는 대표자의 투어에 무조건 같이 센다(2026-12).
        COALESCE(SUM(1 + (
          SELECT COUNT(*) FROM companions c
           WHERE c.registration_id = r.id
             AND c.registers_separately = false
             AND NOT (c.id = ANY(${coveredIds}::uuid[]))
        )) FILTER (WHERE EXISTS (
          SELECT 1 FROM program_options po
          WHERE po.program_id = p.id AND po.is_active
            AND po.id = ANY(r.selected_options)
        )), 0) AS tour_signup_count,
        -- 판정은 has_food_restriction(027) 하나로 모았다. 여기만 예전 조건이
        -- 남아 있어서 대시보드 카드는 4명, 표는 2명이 됐다 — 같은 것을 두
        -- 규칙으로 세면 어느 쪽도 믿을 수 없다.
        COUNT(r.id) FILTER (WHERE has_food_restriction(r.food_requirements))
          AS food_restriction_count,
        -- 등록할 때 "제가 할 수 있는 것" 을 적어 낸 사람(009). 역할을 맡은
        -- 것이 아니라 자원한 것뿐이다 — 고르는 것은 담당자의 몫이다.
        COUNT(r.id) FILTER (
          WHERE COALESCE(array_length(r.volunteer_resources, 1), 0) > 0
        ) AS volunteer_count,
        -- 도착 비행은 주최국 사람을 빼고 센다(2026-11). 그 사람들은 마중이
        -- 필요 없고, 섞이면 공항에 보낼 차가 남는다.
        COUNT(r.id) FILTER (
          WHERE flight_confirmed(r.arrival_flight)
            AND NOT (p.program_type = 'international'
                     AND p.host_country IS NOT NULL
                     AND r.country IS NOT DISTINCT FROM p.host_country)
        ) AS arrival_flight_count,
        -- 출발도 주최국 사람을 뺀다 — 공항에 바래다 줄 사람만 센다.
        COUNT(r.id) FILTER (
          WHERE flight_confirmed(r.departure_flight)
            AND NOT (p.program_type = 'international'
                     AND p.host_country IS NOT NULL
                     AND r.country IS NOT DISTINCT FROM p.host_country)
        ) AS departure_flight_count,
        COUNT(pay.id) FILTER (WHERE pay.status = 'pending') AS pending_payment_count,
        COUNT(pay.id) FILTER (WHERE pay.status = 'confirmed') AS confirmed_payment_count,
        -- 입금 현황 카드는 "확인 n / 전체 m" 한 줄로 말한다. 대기와 확인을
        -- 카드 둘로 나눠 두면 담당자가 둘을 머릿속에서 더해야 한다.
        p.fee_payment, p.tour_payment
      FROM programs p
      -- 이름을 적기 전의 행은 세지 않는다(038). 앱을 열면 등록 행이 먼저
      -- 생기므로, 열어만 보고 만 사람이 참가자 수에 섞인다.
      LEFT JOIN registrations r
        ON r.program_id = p.id AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
      LEFT JOIN payments pay ON pay.registration_id = r.id
      WHERE p.id = ${req.params.id}
      GROUP BY p.id, p.name, p.fee_payment, p.tour_payment
    `;
    // 함께 등록한 동반자(069). 등록 인원과 따로 센다 — 합쳐 버리면 담당자가
    // "몇 명이 등록했나" 와 "몇 명이 오나" 를 구별할 수 없다. 따로 등록한
    // 동반자, 그리고 함께 등록됐지만 자기 계정으로도 등록한 사람은 등록
    // 인원으로 이미 셌으니 넣지 않는다(companion_cover.js).
    stats.companion_count = await jointCompanionHeadcount(req.params.id);
    // 첫 카드의 "외국 n명" 에도 동반자를 넣는다(2026-11). 국제 수양회가
    // 아니면 null 이다.
    stats.foreign_companion_count = await jointCompanionForeign(req.params.id);

    // 카드 안에 보여 줄 최근 몇 줄.
    //
    // **숫자와 같은 요청에서 온다.** 따로 조회하면 카드는 4명인데 미리보기는
    // 둘, 같은 어긋남이 또 생긴다 — 식사 제한과 투어에서 이미 두 번 겪었다.
    const id = req.params.id;
    const LIMIT = 3;

    // 봉사 역할별 현황. 역할 구성은 프로그램에 저장돼 있고(039), 비어 있으면
    // 기본 열세 개를 쓴다.
    const [progRow] = await sql`
      SELECT service_options FROM programs WHERE id = ${id}
    `;
    const serviceSignups = await sql`
      SELECT ss.service_key, ss.status
      FROM service_signups ss
      JOIN registrations r ON r.id = ss.registration_id
      WHERE r.program_id = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
    const serviceRoles = sortRoles(
      rolesOf(progRow?.service_options).filter((x) => x.enabled !== false),
      serviceSignups,
    )
      .map((role) => ({ ...role, ...tallyRole(role, serviceSignups) }))
      .filter((x) => x.needed > 0 || x.filled > 0)
      .slice(0, LIMIT);

    // 자원한 사람 몇 줄. 역할별 부족만 내보내다가, 필요 인원을 아직 아무
    // 역할에도 안 잡아 둔 수양회에서 카드가 "5명" 위에 "아직 없습니다" 를
    // 띄웠다 — 자원자가 없다는 뜻으로 읽힌다. 보여 줄 역할 줄이 없으면
    // 자원한 사람을 대신 보여 준다.
    //
    // 많이 적어 낸 사람이 먼저다. 담당자가 카드에서 찾는 것은 "누구에게
    // 부탁할 수 있나" 이기 때문이다.
    // `assigned` 는 **자원과 다른 것**이다. 자원은 "할 수 있다" 이고 이것은
    // 실제로 맡은 자리다. 카드가 둘을 구별해 말하지 않으면 "자원자 5명" 옆의
    // 빈 줄이 자원자가 없다는 뜻으로 읽힌다. 거절·반려는 맡은 것이 아니다.
    const volunteers = await sql`
      SELECT display_name(r.bible_name, r.real_name) AS name, r.country,
             r.volunteer_resources AS resources,
             (
               SELECT COUNT(*)::int FROM service_signups ss
               WHERE ss.registration_id = r.id
                 AND ss.status NOT IN ('declined', 'rejected')
             ) AS assigned
      FROM registrations r
      WHERE r.program_id = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
        AND COALESCE(array_length(r.volunteer_resources, 1), 0) > 0
      ORDER BY array_length(r.volunteer_resources, 1) DESC, r.real_name
      LIMIT ${LIMIT}
    `;

    // 숙소·말씀조 카드(2026-12-30). 방·조마다 든 사람 수를 세어, 자리가 가장
    // 많이 빈 곳부터 몇 줄 보여 준다 — 담당자가 손댈 곳이 먼저 보이게.
    // 방은 배정 화면과 같은 방식으로 센다: 배정된 사람 + 같은 방을 쓰는
    // 함께 등록한 동반자. 다른 방을 쓰는 동반자는 자기 줄(companion_id)로 든다.
    const [roomRows, groupRows] = await Promise.all([
      sql`
        SELECT TRIM(CONCAT_WS(' ', r.floor, r.name)) AS name,
               (COALESCE(r.capacity, 0) + COALESCE(r.extra_capacity, 0))::int AS capacity,
               (
                 (SELECT COUNT(*) FROM room_assignments ra WHERE ra.room_id = r.id)
                 + (SELECT COUNT(*) FROM room_assignments ra
                      JOIN companions c ON c.registration_id = ra.registration_id
                     WHERE ra.room_id = r.id
                       AND c.registers_separately = false
                       AND c.shares_room = true)
               )::int AS occupants
        FROM rooms r
        WHERE r.program_id = ${id}
        ORDER BY r.floor NULLS FIRST, r.name
      `,
      sql`
        SELECT g.name, g.study_language AS language,
               (SELECT COUNT(*) FROM group_members gm WHERE gm.group_id = g.id)::int AS members
        FROM groups g
        WHERE g.program_id = ${id}
        ORDER BY g.sort_order, g.created_at
      `,
    ]);
    stats.room_count = roomRows.length;
    stats.room_people = roomRows.reduce((a, r) => a + r.occupants, 0);
    stats.group_count = groupRows.length;
    stats.group_people = groupRows.reduce((a, g) => a + g.members, 0);
    const roomPreview = [...roomRows]
      .sort((a, b) => (b.capacity - b.occupants) - (a.capacity - a.occupants))
      .slice(0, LIMIT);
    const groupPreview = [...groupRows]
      .sort((a, b) => a.members - b.members)
      .slice(0, LIMIT);

    const [recent, tours, meals, arrival, departure, payments] = await Promise.all([
      sql`
        SELECT display_name(r.bible_name, r.real_name) AS name, r.country, r.submitted
        FROM registrations r
        WHERE r.program_id = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
        ORDER BY r.created_at DESC LIMIT ${LIMIT}
      `,
      // 투어는 사람이 아니라 투어별 줄을 보여 준다 — 담당자가 먼저 보는 것이
      // "어느 투어가 찼나" 이기 때문이다. 신청자가 없는 투어도 남긴다.
      sql`
        -- 사람 수로 센다 — 함께 등록한 동반자는 무조건 한 자리씩이다(2026-12).
        SELECT o.name, o.capacity,
               COALESCE(SUM(1 + (
                 SELECT COUNT(*) FROM companions c
                  WHERE c.registration_id = r.id
                    AND c.registers_separately = false
                    AND NOT (c.id = ANY(${coveredIds}::uuid[])))) FILTER (WHERE r.id IS NOT NULL), 0)::int
                 AS signup_count
        FROM program_options o
        LEFT JOIN registrations r
          ON r.program_id = ${id} AND o.id = ANY(r.selected_options)
             AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
        WHERE o.program_id = ${id} AND o.is_active
        GROUP BY o.id, o.name, o.capacity
        ORDER BY signup_count DESC, o.name
        LIMIT ${LIMIT}
      `,
      sql`
        SELECT display_name(r.bible_name, r.real_name) AS name, r.country, r.food_requirements AS detail,
               r.submitted
        FROM registrations r
        WHERE r.program_id = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
          AND has_food_restriction(r.food_requirements)
        ORDER BY r.country NULLS LAST, r.real_name LIMIT ${LIMIT}
      `,
      sql`
        SELECT display_name(r.bible_name, r.real_name) AS name, r.country,
               COALESCE(r.arrival_flight->>'flight_no', '') AS detail,
               r.submitted
        FROM registrations r
        WHERE r.program_id = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
          AND flight_confirmed(r.arrival_flight)
          -- 주최국 사람은 뺀다(위 arrival_flight_count 와 같은 규칙).
          AND NOT EXISTS (
            SELECT 1 FROM programs hp
             WHERE hp.id = r.program_id
               AND hp.program_type = 'international'
               AND hp.host_country IS NOT NULL
               AND r.country IS NOT DISTINCT FROM hp.host_country
          )
        ORDER BY r.arrival_flight->>'scheduled_arrival' LIMIT ${LIMIT}
      `,
      // 출발 비행 카드(2026-11). 도착과 같은 규칙 — 주최국 사람은 뺀다.
      sql`
        SELECT display_name(r.bible_name, r.real_name) AS name, r.country,
               COALESCE(r.departure_flight->>'flight_no', '') AS detail,
               r.submitted
        FROM registrations r
        WHERE r.program_id = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
          AND flight_confirmed(r.departure_flight)
          AND NOT EXISTS (
            SELECT 1 FROM programs hp
             WHERE hp.id = r.program_id
               AND hp.program_type = 'international'
               AND hp.host_country IS NOT NULL
               AND r.country IS NOT DISTINCT FROM hp.host_country
          )
        ORDER BY r.departure_flight->>'scheduled_departure' LIMIT ${LIMIT}
      `,
      // 입금은 대기·확인을 한 목록으로 준다. 아직 낸 적이 없는 사람도
      // 넣는다 — 받을 돈이 남은 사람이야말로 담당자가 봐야 할 줄이다.
      sql`
        SELECT display_name(r.bible_name, r.real_name) AS name, r.country,
               COALESCE(pay.status, 'none') AS status,
               pay.amount::text AS detail
        FROM registrations r
        LEFT JOIN payments pay ON pay.registration_id = r.id
        WHERE r.program_id = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
        ORDER BY (COALESCE(pay.status, 'none') = 'confirmed'), r.real_name
        LIMIT ${LIMIT}
      `,
    ]);

    res.json({
      // 이 사람이 맡은 분야(059). null 이면 전부다. 앱은 이것으로 안 맡은
      // 카드를 **감춘다** — 자물쇠로 남기면 못 여는 문을 계속 보게 된다.
      myScopes: req.adminScopes ?? null,
      ...(stats ?? {}),
      // 입금 카드를 보여 줄지 여기서 정한다. 앱이 따로 판단하면 규칙이
      // 두 곳에 생긴다.
      needs_payment_card: needsPaymentCard(stats ?? {}),
      preview: {
        recent,
        tours,
        meals,
        arrival,
        departure,
        payments,
        services: serviceRoles,
        volunteers,
        rooms: roomPreview,
        groups: groupPreview,
      },
    });
  } catch (err) {
    console.error('통계 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /programs/:id/registrations - 참가자 전체 목록 (리더 전용)
router.get('/:id/registrations', requireAuth, requireProgramAdmin,
  requireScope('registration'), async (req, res) => {
  try {
    // 권한은 requireProgramAdmin 이 봤다(공동 관리자 포함).
    const [program] = await sql`
      SELECT id FROM programs WHERE id = ${req.params.id} AND is_active = true
    `;
    if (!program) return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });

    // 질병 정보(medical_conditions)는 목록에 싣지 않는다.
    //
    // 화면에 표시하지 않더라도 SELECT r.* 로 보내면 브라우저까지 전달되어
    // 개발자도구·네트워크 로그에 그대로 남는다. 건강 정보는 가장 민감한 항목이므로
    // "필요한 사람이 필요할 때만" 원칙을 적용한다.
    //
    // 대신 has_medical_note 로 존재 여부만 알린다 — 담당자가 누구를 확인해야
    // 하는지는 알 수 있어야 하고, 상세는 아래 전용 엔드포인트로 따로 조회한다.
    const registrations = await sql`
      SELECT
        r.id, r.program_id, r.user_id, r.country, r.branch,
        r.real_name, r.bible_name, r.gender, r.age, r.phone,
        -- 말씀 공부 언어(034). 첫째가 주 언어다. 명단의 "공부 언어" 칸(2026-12).
        r.study_languages,
        -- 동반자(069). 명단에서 참가자 이름 옆에 붙인다 — 누가 혼자 오고
        -- 누가 가족과 오는지가 표를 훑으면서 보여야 한다.
        --
        -- 따로 등록하는 동반자와 못 하는 동반자를 함께 준다. 화면이 둘을
        -- 갈라 보여 준다 — 앞쪽은 자기 줄이 명단에 따로 있고, 뒤쪽은
        -- 이 줄이 곧 그 사람이다.
        COALESCE((
          SELECT json_agg(json_build_object(
                   'id', c.id,
                   'name', c.real_name,
                   'age', c.age,
                   'gender', c.gender,
                   'registersSeparately', c.registers_separately,
                   'occupiesBed', c.occupies_bed,
                   -- 대표자와 같은 방을 쓰는가. 명단의 숙소 칸이 어느 방을 적을지 본다.
                   'sharesRoom', c.shares_room,
                   -- 도착·출발 표에서 동반자 줄을 펼 때 같은 편인지 본다.
                   'sameFlightAsPrimary', c.same_flight_as_primary)
                 ORDER BY c.registers_separately DESC, c.age NULLS LAST)
            FROM companions c WHERE c.registration_id = r.id
        ), '[]'::json) AS companions,
        -- 이름을 안 적고 제출한 사람이 빈 줄로 보이면 담당자가 누구인지
        -- 알 수 없다(055). 로그인한 계정 이름을 대신 준다 — 본인이 적은
        -- 것은 아니므로 앱이 "계정 이름" 이라고 밝혀 보여 준다.
        CASE WHEN COALESCE(btrim(r.real_name), '') = ''
                  AND COALESCE(btrim(r.bible_name), '') = ''
             THEN NULLIF(btrim(COALESCE(u.name, '')), '') END AS account_name,
        r.arrival_flight, r.departure_flight,
        -- 투어 때 타는 비행기(081). 참가자 편집 창의 항공 탭이 쓴다.
        r.tour_flights, r.home_from_tour,
        -- 확정 항공편인지. 예상 날짜만 적은 사람을 담당자가 구분해야 한다.
        flight_confirmed(r.arrival_flight) AS arrival_confirmed,
        flight_confirmed(r.departure_flight) AS departure_confirmed,
        r.food_requirements, r.skips_breakfast,
        r.selected_options, r.roommate_preference,
        r.volunteer_resources, r.volunteer_note,
        r.church_since, r.church_role,
        r.needs_pickup, r.service_declined,
        -- 도착 마중·숙소(086). 담당자가 도착 표에서 적는다.
        r.arrival_pickup_by, r.arrival_lodging,
        r.arrival_greeter, r.after_retreat_lodging,
        r.departure_driver, r.departure_note,
        -- 수양회 전후 숙박(028). 담당자가 호텔에 방을 잡으려면 등급과 박수를
        -- 함께 봐야 한다.
        r.hotel_option_key, r.hotel_nights_before, r.hotel_nights_after,
        -- 앞·뒤 숙소를 스스로 해결하는가(074·075). 그쪽은 담당자가 방을 안 잡는다.
        r.hotel_before_self, r.hotel_after_self,
        -- 숙박비는 **참가비와 따로** 본다(060). 합치면 "참가비가 왜 이렇게
        -- 비싸냐" 는 물음에 담당자가 답할 수 없다.
        (
          SELECT COALESCE(
            -- 스스로 해결하는 쪽 박수는 값에서 뺀다(074·075). chargeableNights 와 같은 규칙.
            (CASE WHEN r.hotel_before_self THEN 0
                  ELSE COALESCE(r.hotel_nights_before,0) END
              + CASE WHEN r.hotel_after_self THEN 0
                     ELSE COALESCE(r.hotel_nights_after,0) END)
            * NULLIF((o->>'pricePerNight')::numeric, 0), 0)
          FROM jsonb_array_elements(COALESCE(p.hotel_options, '[]'::jsonb)) o
          WHERE o->>'key' = r.hotel_option_key
          LIMIT 1
        )::numeric AS hotel_cost,
        r.total_cost, r.submitted, r.created_at, r.updated_at,
        r.fee_tier,
        r.discount_requested, r.discount_option_key, r.discount_option_label,
        r.discount_option_labels,
        r.discount_reason, r.discount_status, r.discount_amount, r.discount_note,
        (r.medical_conditions IS NOT NULL AND r.medical_conditions <> '')
          AS has_medical_note,
        json_build_object(
          'status', pay.status,
          'amount', pay.amount,
          'receipt_image_url', pay.receipt_image_url
        ) AS payment,
        -- 낼 돈. total_cost 는 저장된 값이고, 참가비를 안 고른 옛 행은
        -- 0 이다. 그런 행에는 수양회의 기본 참가비를 대신 쓴다 — 표에서
        -- 0 원으로 보이면 받으러 가지 않는다(054).
        GREATEST(
          COALESCE(NULLIF(r.total_cost, 0), p.fee_basic, 0),
          0
        )::numeric AS amount_due
      FROM registrations r
      JOIN programs p ON p.id = r.program_id
      LEFT JOIN payments pay ON pay.registration_id = r.id
      LEFT JOIN users u ON u.id = r.user_id
      -- 아직 아무것도 안 적은 행은 참가자가 아니다(038). 카드의 숫자도 같은
      -- 판정을 쓴다 — 한쪽만 거르면 "10명인데 9명만 보인다" 가 된다.
      -- 제출한 사람은 이름이 비어도 넣는다(055).
      WHERE r.program_id = ${req.params.id}
        AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
      ORDER BY r.created_at ASC
    `;

    // 함께 등록했는데 자기 계정으로도 등록한 동반자(companion_cover.js).
    // 그 사람은 자기 줄로 이미 세므로, 앱이 동반자까지 셀 때 빼도록
    // 표시한다. 표시가 없으면 같은 사람이 두 번 세어진다.
    const coverByReg = await loadCoverMap(req.params.id);
    const covered = new Set([...coverByReg.values()].map((v) => v.companionId));
    if (covered.size > 0) {
      for (const r of registrations) {
        for (const c of r.companions ?? []) {
          if (covered.has(c.id)) c.hasOwnRegistration = true;
        }
      }
    }

    // 분반(말씀조)·숙소 이름(2026-12). 명단에서 누가 몇 조, 몇 호인지 본다.
    // 찾는 규칙은 참가자의 "내 방·내 조" 와 같다(roster_placement.js).
    const [groupRows, roomRows] = await Promise.all([
      sql`
        SELECT gm.registration_id, gm.companion_id, g.name
          FROM group_members gm JOIN groups g ON g.id = gm.group_id
         WHERE g.program_id = ${req.params.id}
      `,
      sql`
        SELECT ra.registration_id, ra.companion_id, rm.name
          FROM room_assignments ra JOIN rooms rm ON rm.id = ra.room_id
         WHERE rm.program_id = ${req.params.id}
      `,
    ]);
    attachPlacements(registrations, groupRows, roomRows, coverByReg);

    res.json(registrations);
  } catch (err) {
    console.error('참가자 목록 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /programs/:id/registrations — 담당자가 등록을 대신 만든다 (084)
//
// 앱을 못 쓰는 사람, 현장에서 종이로 받은 사람, 전화로만 연락하는 사람.
// 이름(과 아는 경우 이메일)만 받아 빈 등록을 만들고, 나머지는 앱이 곧바로
// 여는 편집 창이 기존 길(PATCH …/travel, PUT …/companions 등)로 채운다.
//
// 409 는 두 가지다:
//   conflict: 'account' — 그 이메일의 계정은 이미 등록이 있다. 그것을 연다.
//   conflict: 'name'    — 같은 이름의 등록이 있다. allowDuplicate 로 다시 보내면 만든다.
router.post(
  '/:id/registrations',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration'),
  async (req, res) => {
    const plan = planAdminRegistration(req.body);
    if (plan.error) return res.status(400).json({ error: plan.error });
    try {
      const out = await createAdminRegistration(req.params.id, plan, req.user.userId);
      if (out.conflict === 'account') {
        return res.status(409).json({
          error: '이 계정은 이미 등록이 있습니다', conflict: 'account', id: out.id,
        });
      }
      if (out.conflict === 'name') {
        return res.status(409).json({
          error: '같은 이름의 등록이 이미 있습니다', conflict: 'name', id: out.id,
        });
      }
      await recountRegistrationTotal(out.id);
      console.log(`[ADMIN-REG] program=${req.params.id} reg=${out.id} by=${req.user.userId}`);
      res.status(201).json({ id: out.id });
    } catch (err) {
      console.error('대신 등록 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// PATCH /programs/:id/registrations/:registrationId — 한 사람의 등록·입금 손보기
//
// 담당자가 명단을 보다가 그 자리에서 고쳐야 하는 것들이 있다:
//   - 현장에서 등록서를 대신 받아 적어 준 사람의 **등록 완료**
//   - 그 사람이 **낼 돈**과 **받았는지**
//
// 지금까지 입금은 등록자가 올린 것을 담당자가 승인/반려하는 길뿐이었다.
// 그런데 현금을 그 자리에서 받는 수양회가 대부분이고, 그때는 올릴 영수증도
// 없다. 담당자가 직접 적을 수 있어야 한다.
//
// **금액과 상태는 함께 다룬다.** 금액만 적고 상태를 안 정하면 "얼마를
// 받을지는 아는데 받았는지는 모르는" 줄이 생긴다.
router.patch(
  '/:id/registrations/:registrationId',
  requireAuth,
  requireProgramAdmin,
  // 등록 완료는 등록 담당이, 낼 돈·받은 돈은 회계 담당이 손댄다.
  requireScope('registration', 'ledger'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    const body = req.body ?? {};

    try {
      const [reg] = await sql`
        SELECT id FROM registrations
        WHERE id = ${registrationId} AND program_id = ${programId}
      `;
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });

      // 기본 정보 — 이름·성경 이름·나라·지부·성별·나이·전화·식사·참가비 등급·공부 언어.
      // 보낸 칸만 바꾼다(services/profile_edit.js).
      let tierChanged = false;
      if (body.profile && typeof body.profile === 'object') {
        // 회계만 맡은 분은 돈만 고친다. 이름·지부는 등록 담당의 일이다.
        const mine = req.adminScopes;
        if (Array.isArray(mine) && !mine.includes('registration')) {
          return res.status(403).json({ error: '이 분야는 맡지 않으셨습니다' });
        }
        const { set, error } = cleanProfile(body.profile);
        if (error) return res.status(400).json({ error });
        const on = (k) => Object.prototype.hasOwnProperty.call(set, k);
        if (Object.keys(set).length > 0) {
          // 열 이름은 보간할 수 없으므로 칸마다 "보냈으면 새 값, 아니면 그대로".
          await sql`
            UPDATE registrations SET
              real_name = CASE WHEN ${on('real_name')} THEN ${set.real_name ?? null} ELSE real_name END,
              bible_name = CASE WHEN ${on('bible_name')} THEN ${set.bible_name ?? null} ELSE bible_name END,
              country = CASE WHEN ${on('country')} THEN ${set.country ?? null} ELSE country END,
              branch = CASE WHEN ${on('branch')} THEN ${set.branch ?? null} ELSE branch END,
              gender = CASE WHEN ${on('gender')} THEN ${set.gender ?? null} ELSE gender END,
              age = CASE WHEN ${on('age')} THEN ${set.age ?? null}::int ELSE age END,
              phone = CASE WHEN ${on('phone')} THEN ${set.phone ?? null} ELSE phone END,
              food_requirements = CASE WHEN ${on('food_requirements')}
                                       THEN ${set.food_requirements ?? null} ELSE food_requirements END,
              fee_tier = CASE WHEN ${on('fee_tier')} THEN ${set.fee_tier ?? null} ELSE fee_tier END,
              study_language = CASE WHEN ${on('study_language')}
                                    THEN ${set.study_language ?? null} ELSE study_language END,
              study_languages = CASE WHEN ${on('study_languages')}
                                     THEN ${set.study_languages ?? []}::text[] ELSE study_languages END,
              -- 담당자가 한 사람씩 정한 언어는 본인이 고른 것으로 친다(089 의
              -- 한꺼번에 채운 값과 다르다). 말씀조 규칙이 이 값을 따른다.
              study_language_auto = CASE WHEN ${on('study_languages')}
                                         THEN false ELSE study_language_auto END,
              updated_at = NOW()
            WHERE id = ${registrationId}
          `;
          // 등급이 바뀌면 참가비가 바뀐다 — 아이 몫(073)도 등급을 따라간다.
          tierChanged = on('fee_tier');
          noteAdminEdit(registrationId, 'profile', req.user.userId);
        }
      }
      if (tierChanged) await recountRegistrationTotal(registrationId);

      // 등록 완료 여부. 본문에 없으면 손대지 않는다.
      if (typeof body.submitted === 'boolean') {
        noteAdminEdit(registrationId, 'payment', req.user.userId);
        await sql`
          UPDATE registrations SET submitted = ${body.submitted}, updated_at = NOW()
          WHERE id = ${registrationId}
        `;
      }

      // 입금. payments 는 등록 하나에 한 줄이다(001 의 UNIQUE).
      if (Object.prototype.hasOwnProperty.call(body, 'payment')) {
        noteAdminEdit(registrationId, 'payment', req.user.userId);
        const pay = body.payment;
        if (pay === null) {
          // 잘못 적었을 때 되돌릴 길. 줄을 지운다.
          await sql`DELETE FROM payments WHERE registration_id = ${registrationId}`;
        } else {
          const amount = Number(pay?.amount);
          if (!Number.isFinite(amount) || amount < 0) {
            return res.status(400).json({ error: '금액이 올바르지 않습니다' });
          }
          const status = ['pending', 'confirmed', 'rejected'].includes(pay?.status)
            ? pay.status
            : 'pending';
          await sql`
            INSERT INTO payments (registration_id, amount, status, note)
            VALUES (${registrationId}, ${amount}, ${status}, ${pay?.note ?? null})
            ON CONFLICT (registration_id) DO UPDATE
              SET amount = ${amount},
                  status = ${status},
                  note = ${pay?.note ?? null},
                  confirmed_by = ${status === 'confirmed' ? (req.user.leaderId ?? null) : null},
                  confirmed_at = ${status === 'confirmed' ? new Date() : null}
          `;
        }
      }

      const [row] = await sql`
        SELECT r.id, r.submitted, r.real_name, r.bible_name, r.country, r.branch,
               r.gender, r.age, r.phone, r.food_requirements, r.fee_tier, r.total_cost,
               r.study_languages,
               json_build_object('status', pay.status, 'amount', pay.amount) AS payment
        FROM registrations r
        LEFT JOIN payments pay ON pay.registration_id = r.id
        WHERE r.id = ${registrationId}
      `;
      res.json(row);
    } catch (err) {
      console.error('참가자 수정 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

/// 비행 일정·전후 숙박을 다시 맞춘다. 본문에 없는 칸은 그대로 두고, 박수와
/// 낼 돈은 등록 라우트와 같은 규칙으로 다시 낸다. 등록이 없으면 null.
///
/// 투어를 고쳐도 부른다 — 숙박이 든 투어의 끝날까지는 이미 묵으므로 박수가
/// 달라진다. 투어만 바꾸고 박수를 그대로 두면 숙박비가 두 번 붙는다.
async function applyTravel(programId, registrationId, body) {
  const [existing] = await sql`
    SELECT r.id, r.country, r.selected_options,
           r.arrival_flight, r.departure_flight,
           r.hotel_option_key, r.hotel_nights_before, r.hotel_nights_after,
           r.hotel_before_self, r.hotel_after_self,
           r.tour_flights, r.home_from_tour
      FROM registrations r
     WHERE r.id = ${registrationId} AND r.program_id = ${programId}
  `;
  if (!existing) return null;

  const [program] = await sql`
    SELECT start_date, end_date, hotel_options, host_country
      FROM programs WHERE id = ${programId}
  `;
  const picked = Array.isArray(existing.selected_options)
    ? existing.selected_options
    : [];
  // 숙박이 든 투어의 끝날까지는 이미 묵는다 — 등록 라우트와 같은 조회.
  const tours = picked.length
    ? await sql`
        SELECT end_date AS end, includes_lodging AS "includesLodging",
               est_lodging_cost AS "estLodgingCost"
          FROM program_options
         WHERE program_id = ${programId}
           AND id = ANY(${picked}) AND end_date IS NOT NULL`
    : [];

  const plan = planTravelEdit({ existing, program, tours, body });

  // 투어 때 타는 비행기(081). 본문에 없으면 지금 값 — 다만 지금 고른 투어로
  // 늘 다시 다듬는다(투어 탭에서 투어를 뺀 뒤에도 이 함수가 불린다).
  const sentKey = (k) => Object.prototype.hasOwnProperty.call(body ?? {}, k);
  const homeFromTour =
    picked.length > 0 &&
    (sentKey('homeFromTour')
      ? body.homeFromTour === true
      : existing.home_from_tour === true);
  const tourFlights = normalizeTourFlights(
    sentKey('tourFlights') ? body.tourFlights : (existing.tour_flights ?? []),
    { tourIds: picked, homeFromTour },
  );

  await sql`
    UPDATE registrations
       SET arrival_flight = ${plan.arrival ? JSON.stringify(plan.arrival) : null},
           departure_flight = ${plan.departure ? JSON.stringify(plan.departure) : null},
           hotel_option_key = ${plan.hotelKey},
           hotel_nights_before = ${plan.nightsBefore},
           hotel_nights_after = ${plan.nightsAfter},
           hotel_before_self = ${plan.beforeSelf},
           hotel_after_self = ${plan.afterSelf},
           tour_flights = ${JSON.stringify(tourFlights)},
           home_from_tour = ${homeFromTour},
           updated_at = NOW()
     WHERE id = ${registrationId}
  `;
  const total = await recountRegistrationTotal(registrationId);

  return {
    id: registrationId,
    arrival_flight: plan.arrival,
    departure_flight: plan.departure,
    hotel_option_key: plan.hotelKey,
    hotel_nights_before: plan.nightsBefore,
    hotel_nights_after: plan.nightsAfter,
    hotel_before_self: plan.beforeSelf,
    hotel_after_self: plan.afterSelf,
    hotel_dropped: plan.hotelDropped,
    tour_flights: tourFlights,
    home_from_tour: homeFromTour,
    total_cost: total,
  };
}

// PATCH /programs/:id/registrations/:registrationId/travel — 비행 일정·전후 숙박
//
// "비행기가 바뀌었어요" 를 전화로만 알려 오는 사람이 많다. 담당자가 그 자리에서
// 고칠 수 있어야 배차와 방이 옛 일정으로 잡히지 않는다.
//
// 박수와 숙박비는 등록 라우트와 **같은 규칙**으로 다시 낸다
// (services/travel_edit.js → registration_recount.js). 비행편을 고쳤는데
// 숙박비가 옛것으로 남으면 낼 돈이 조용히 틀린다.
router.patch(
  '/:id/registrations/:registrationId/travel',
  requireAuth,
  requireProgramAdmin,
  // 명단·배차·숙소 담당 모두 이 일을 받는다.
  requireScope('registration', 'transport', 'rooms'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    try {
      const out = await applyTravel(programId, registrationId, req.body ?? {});
      if (!out) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      // 본인에게 메일로 알린다 — 몇 분 모았다가 한 통(services/edit_mail.js).
      noteAdminEdit(registrationId, 'travel', req.user.userId);
      // 같은 편으로 오는 사람들의 "시각 미정" 을 이 시각으로 채운다.
      fillSameFlightLater(programId);
      res.json(out);
    } catch (err) {
      console.error('비행·숙박 수정 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// PATCH /programs/:id/registrations/:registrationId/arrival-care
//   도착 표의 맞이·픽업·수양회 이후 숙소(086·087), 출발 표의 공항까지·특이사항(088)
//
// 담당자끼리 나누는 준비 메모라 본인에게 메일을 보내지 않는다. 넣은 칸만
// 바뀌고, 빈 글은 "아직 안 정함" 으로 지운다. 표에서 칸 하나씩 고치므로
// 한 번에 한 칸만 와도 된다.
const CARE_FIELDS = {
  greeter: 'arrival_greeter',
  pickupBy: 'arrival_pickup_by',
  lodging: 'arrival_lodging',
  afterLodging: 'after_retreat_lodging',
  departureDriver: 'departure_driver',
  departureNote: 'departure_note',
};
router.patch(
  '/:id/registrations/:registrationId/arrival-care',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration', 'transport', 'rooms'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    const body = req.body ?? {};
    const clean = (v) => {
      if (v === null) return null;
      if (typeof v !== 'string') return undefined;
      const t = v.trim().slice(0, 200);
      return t === '' ? null : t;
    };
    const has = (k) => Object.prototype.hasOwnProperty.call(body, k);
    const val = {};
    for (const k of Object.keys(CARE_FIELDS)) {
      val[k] = has(k) ? clean(body[k]) : undefined;
    }
    if (Object.values(val).every((v) => v === undefined)) {
      return res.status(400).json({ error: '바꿀 값이 없습니다' });
    }
    // 컬럼 이름은 보간할 수 없으므로 칸마다 CASE 로 적는다.
    const set = (k) => val[k] !== undefined;
    try {
      const [row] = await sql`
        UPDATE registrations SET
          arrival_greeter = CASE WHEN ${set('greeter')} THEN ${val.greeter ?? null}::text
                                 ELSE arrival_greeter END,
          arrival_pickup_by = CASE WHEN ${set('pickupBy')} THEN ${val.pickupBy ?? null}::text
                                   ELSE arrival_pickup_by END,
          arrival_lodging = CASE WHEN ${set('lodging')} THEN ${val.lodging ?? null}::text
                                 ELSE arrival_lodging END,
          after_retreat_lodging = CASE WHEN ${set('afterLodging')} THEN ${val.afterLodging ?? null}::text
                                       ELSE after_retreat_lodging END,
          departure_driver = CASE WHEN ${set('departureDriver')} THEN ${val.departureDriver ?? null}::text
                                  ELSE departure_driver END,
          departure_note = CASE WHEN ${set('departureNote')} THEN ${val.departureNote ?? null}::text
                                ELSE departure_note END
         WHERE id = ${registrationId} AND program_id = ${programId}
        RETURNING id, arrival_greeter, arrival_pickup_by, arrival_lodging,
                  after_retreat_lodging, departure_driver, departure_note
      `;
      if (!row) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      res.json(row);
    } catch (err) {
      console.error('도착 맞이·픽업·숙소 수정 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// ─── 담당자가 고치는 동반자·투어 ───────────────────────────
//
// 명단에서 한 사람을 열어 동반자와 투어를 고친다. 참가자 본인이 쓰는 것과
// **같은 저장 함수**를 쓴다(services/companion_save.js) — 침대·분반 규칙이
// 두 벌이 되면 담당자가 고친 줄만 다르게 들어간다.

async function regOf(programId, registrationId) {
  const [reg] = await sql`
    SELECT id FROM registrations
     WHERE id = ${registrationId} AND program_id = ${programId}
  `;
  return reg ?? null;
}

// GET /programs/:id/registrations/:registrationId/companions
router.get(
  '/:id/registrations/:registrationId/companions',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration'),
  async (req, res) => {
    try {
      const reg = await regOf(req.params.id, req.params.registrationId);
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      res.json(await listCompanions(reg.id));
    } catch (err) {
      console.error('담당자 동반자 조회 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// PUT /programs/:id/registrations/:registrationId/companions — 목록 전체 맞추기
// body: PUT /companions/:programId/me 와 같다.
router.put(
  '/:id/registrations/:registrationId/companions',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration'),
  async (req, res) => {
    const list = Array.isArray(req.body?.companions) ? req.body.companions : [];
    if (list.length > 15) {
      return res.status(400).json({ error: '동반자는 최대 15명까지입니다' });
    }
    try {
      const reg = await regOf(req.params.id, req.params.registrationId);
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      const before = await companionNamesOf(reg.id);
      const saved = await saveCompanionList(reg.id, list);
      noteAdminEdit(reg.id, 'companions', req.user.userId);
      let totalCost = null;
      try {
        totalCost = await recountRegistrationTotal(reg.id);
      } catch (err) {
        console.error('담당자 동반자 저장 후 낼 돈 재계산 실패:', err);
      }
      // 이 동반자들이 자기 계정으로도 등록했으면 그 등록의 낼 돈이 바뀐다
      // (대표자가 낸다, companion_cover.js). 지운 사람도 넣는다 — 풀려야 한다.
      recountNamesakes(reg.id, [...before, ...list.map((c) => c?.realName)]).catch(
        (err) => console.error('동반자 이름이 같은 등록 재계산 실패:', err),
      );
      res.json({ count: saved.length, companions: saved, totalCost });
    } catch (err) {
      console.error('담당자 동반자 저장 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// PUT /programs/:id/registrations/:registrationId/tours
// body: { selectedOptions: [투어 id], companionTours: { 투어 id: [동반자 id] } }
//
// 대표자의 투어와 동반자마다의 투어(080)를 한 번에 맞춘다. 담당자는 정원이
// 찼어도 넣을 수 있다 — 자리를 더 구했다는 연락을 받고 넣는 사람이 담당자다.
router.put(
  '/:id/registrations/:registrationId/tours',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    try {
      const reg = await regOf(programId, registrationId);
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      const [active, comps] = await Promise.all([
        sql`SELECT id FROM program_options WHERE program_id = ${programId} AND is_active = true`,
        sql`SELECT id FROM companions
             WHERE registration_id = ${registrationId} AND registers_separately = false`,
      ]);
      const plan = planTours({
        selected: req.body?.selectedOptions,
        companionTours: req.body?.companionTours,
        activeIds: active.map((o) => o.id),
        companionIds: comps.map((c) => c.id),
      });
      await sql.transaction(async (client) => {
        await client.query(
          'UPDATE registrations SET selected_options = $2::uuid[], updated_at = NOW() WHERE id = $1',
          [registrationId, plan.selected],
        );
        // 따로 등록하는 동반자의 투어는 그분 등록에서 정한다 — 비운다.
        await client.query(
          `UPDATE companions SET tour_ids = '{}'::uuid[]
            WHERE registration_id = $1 AND registers_separately = true`,
          [registrationId],
        );
        for (const [cid, tours] of plan.toursOf) {
          await client.query(
            'UPDATE companions SET tour_ids = $2::uuid[] WHERE id = $1',
            [cid, tours],
          );
        }
      });
      noteAdminEdit(registrationId, 'tours', req.user.userId);
      // 숙박이 든 투어는 박수를 바꾼다 — 비행 일정 셈을 다시 한다.
      const travel = await applyTravel(programId, registrationId, {});
      res.json({
        selected_options: plan.selected,
        companion_tours: Object.fromEntries(plan.toursOf),
        hotel_nights_before: travel?.hotel_nights_before,
        hotel_nights_after: travel?.hotel_nights_after,
        total_cost: travel?.total_cost ?? null,
      });
    } catch (err) {
      console.error('담당자 투어 수정 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// ─── 참석 취소 (076) ─────────────────────────────────────────
//
// 담당자가 대신 취소하는 길. 전화나 메신저로 "못 갑니다" 라고만 알려 오는
// 사람이 대부분이라, 본인 취소만으로는 명단이 정리되지 않는다.
// 되살리는 길도 함께 둔다 — 잘못 누르거나 마음을 바꾸는 일이 흔하다.

// GET /programs/:id/registrations/cancelled — 취소된 사람들
//
// 명단에서는 빠지지만 **사라지면 안 된다.** 이미 낸 돈을 돌려줄지 정해야
// 하므로 입금을 함께 준다.
router.get(
  '/:id/registrations/cancelled',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration', 'ledger'),
  async (req, res) => {
    try {
      const rows = await sql`
        SELECT r.id, r.real_name, r.bible_name,
               display_name(r.bible_name, r.real_name) AS name,
               r.country, r.branch, r.submitted,
               r.cancelled_at, r.cancel_reason, r.cancel_reason_code,
               (r.cancelled_by IS NOT DISTINCT FROM r.user_id) AS cancelled_by_self,
               cu.name AS cancelled_by_name,
               -- 함께 등록한 동반자 수만큼 자리가 비었다(082 화면의 "비워진 자리").
               1 + (SELECT COUNT(*) FROM companions c
                     WHERE c.registration_id = r.id
                       AND c.registers_separately = false)::int AS heads,
               r.refunded_at, r.refunded_amount, ru.name AS refunded_by_name,
               json_build_object('status', pay.status, 'amount', pay.amount) AS payment
          FROM registrations r
          LEFT JOIN payments pay ON pay.registration_id = r.id
          LEFT JOIN users cu ON cu.id = r.cancelled_by
          LEFT JOIN users ru ON ru.id = r.refunded_by
         WHERE r.program_id = ${req.params.id} AND r.cancelled_at IS NOT NULL
         ORDER BY r.cancelled_at DESC
      `;
      res.json(rows);
    } catch (err) {
      console.error('취소 명단 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// POST /programs/:id/registrations/:registrationId/cancel — 담당자가 취소
router.post(
  '/:id/registrations/:registrationId/cancel',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    try {
      const [reg] = await sql`
        SELECT id FROM registrations
         WHERE id = ${registrationId} AND program_id = ${programId}
      `;
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      await cancelRegistration({
        registrationId,
        byUserId: req.user.userId,
        reason: req.body?.reason,
        reasonCode: normalizeCancelReasonCode(req.body?.reasonCode),
      });
      noteAdminEdit(registrationId, 'cancel', req.user.userId);
      res.json({ success: true });
    } catch (err) {
      console.error('참석 취소(담당자) 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// POST /programs/:id/registrations/:registrationId/restore — 취소 되돌리기
router.post(
  '/:id/registrations/:registrationId/restore',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    try {
      const [reg] = await sql`
        SELECT id FROM registrations
         WHERE id = ${registrationId} AND program_id = ${programId}
      `;
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      await restoreRegistration(registrationId, req.user.userId, 'restore');
      res.json({ success: true });
    } catch (err) {
      console.error('취소 되돌리기 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// POST /programs/:id/registrations/:registrationId/refund — 환불함 표시(082)
// DELETE 같은 주소 — 표시 거두기
//
// 돈을 다루는 사람(ledger)과 명단을 다루는 사람(registration) 모두 한다.
// 전화로 취소를 받은 사람이 그 자리에서 "돌려드렸습니다" 까지 끝내는 일이 흔하다.
router.post(
  '/:id/registrations/:registrationId/refund',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration', 'ledger'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    try {
      const [reg] = await sql`
        SELECT r.id, r.cancelled_at, pay.amount AS paid, pay.status AS pay_status
          FROM registrations r
          LEFT JOIN payments pay ON pay.registration_id = r.id
         WHERE r.id = ${registrationId} AND r.program_id = ${programId}
      `;
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      if (!reg.cancelled_at) {
        return res.status(409).json({ error: '취소한 사람에게만 환불을 표시합니다' });
      }
      const paid = reg.pay_status === 'confirmed' ? reg.paid : 0;
      const amount = normalizeRefundAmount(req.body?.amount, paid);
      if (amount === null) return res.status(400).json({ error: '금액이 올바르지 않습니다' });
      const row = await markRefund({ registrationId, byUserId: req.user.userId, amount });
      res.json(row ?? {});
    } catch (err) {
      console.error('환불 표시 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

router.delete(
  '/:id/registrations/:registrationId/refund',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration', 'ledger'),
  async (req, res) => {
    const { id: programId, registrationId } = req.params;
    try {
      const [reg] = await sql`
        SELECT id FROM registrations
         WHERE id = ${registrationId} AND program_id = ${programId}
      `;
      if (!reg) return res.status(404).json({ error: '참가자를 찾을 수 없습니다' });
      await markRefund({ registrationId, byUserId: req.user.userId, amount: null });
      res.json({ success: true });
    } catch (err) {
      console.error('환불 표시 거두기 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// GET /programs/:id/cancel-log — 취소·되살리기·다시 제출·환불 기록(082)
//
// 누가 언제 무엇을 했는지. 되살린 사람은 취소 명단에서 빠지므로, 기록이
// 아니면 "취소했다가 되살렸다" 는 것이 어디에도 남지 않는다.
router.get(
  '/:id/cancel-log',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration', 'ledger'),
  async (req, res) => {
    try {
      const rows = await sql`
        SELECT l.id, l.registration_id, l.action, l.by_name, l.by_role,
               l.reason_code, l.reason, l.amount, l.created_at,
               display_name(r.bible_name, r.real_name) AS name
          FROM registration_cancel_log l
          JOIN registrations r ON r.id = l.registration_id
         WHERE l.program_id = ${req.params.id}
         ORDER BY l.created_at DESC
         LIMIT 500
      `;
      res.json(rows);
    } catch (err) {
      console.error('취소 기록 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// PATCH /programs/:id/registrations/:registrationId/discount - 할인 신청 판단 (리더 전용)
//
// 신청과 판단을 분리한다. 등록자는 PUT /registrations/:programId/me 로 신청만 남기고
// (status 는 항상 'requested' 로 서버가 정한다), 확정 금액은 여기서만 정해진다.
router.patch(
  '/:id/registrations/:registrationId/discount',
  requireAuth,
  requireProgramAdmin,
  requireScope('ledger'),
  async (req, res) => {
    const { status, amount, note } = req.body;

    if (!['approved', 'rejected', 'requested'].includes(status)) {
      return res.status(400).json({ error: 'status 는 approved/rejected/requested 중 하나여야 합니다' });
    }
    const value = parseFee(amount);
    if (Number.isNaN(value)) {
      return res.status(400).json({ error: '할인 금액은 0 이상의 숫자여야 합니다' });
    }
    // 승인인데 금액이 없으면 "얼마를 깎아줬는지" 아무도 모르는 상태로 남는다.
    if (status === 'approved' && value === null) {
      return res.status(400).json({ error: '승인하려면 할인 금액이 필요합니다' });
    }

    try {
      const [target] = await sql`
        SELECT r.id FROM registrations r
        JOIN programs p ON p.id = r.program_id
        WHERE r.id = ${req.params.registrationId}
          AND r.program_id = ${req.params.id}
      `;
      // 권한은 위의 requireProgramAdmin·requireScope 가 이미 봤다. 여기서
      // leader_id 를 또 보면 장부를 맡은 공동 관리자가 늘 막힌다.
      if (!target) return res.status(404).json({ error: '등록을 찾을 수 없습니다' });

      await sql`
        UPDATE registrations SET
          discount_status = ${status},
          discount_amount = ${status === 'approved' ? value : null},
          discount_note   = ${note ?? null},
          updated_at      = NOW()
        WHERE id = ${req.params.registrationId}
      `;

      console.log(`[DISCOUNT] ${status} | registrationId=${req.params.registrationId} amount=${value ?? '-'} leaderId=${req.user.leaderId} email=${req.user.email}`);
      res.json({ ok: true });
    } catch (err) {
      console.error('할인 판단 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  }
);

// GET /programs/:id/registrations/:registrationId/medical
// 질병 정보 상세. 목록에서 빼둔 것을 한 사람 단위로만 조회한다.
//
// 안전상 담당자가 알아야 하는 정보이므로 막지는 않되, 목록으로 한꺼번에
// 흘러나가지 않게 한다. 누가 언제 열람했는지 로그로 남긴다.
router.get(
  '/:id/registrations/:registrationId/medical',
  requireAuth,
  // 의료 담당과 만든 사람만 본다(059). 열람 기록은 그대로 남는다.
  requireProgramAdmin,
  requireScope('medical'),
  async (req, res) => {
    try {
      // 권한은 requireProgramAdmin·requireScope('medical') 가 본다. 예전에는
      // 여기서 leader_id 를 또 봐서 의료를 맡은 공동 관리자도 막혔다.
      const [row] = await sql`
        SELECT id, real_name, medical_conditions
        FROM registrations
        WHERE id = ${req.params.registrationId} AND program_id = ${req.params.id}
      `;
      if (!row) return res.status(404).json({ error: '등록을 찾을 수 없습니다' });

      console.log(
        `[MEDICAL-ACCESS] leader=${req.user.userId} program=${req.params.id} registration=${row.id}`,
      );
      res.json({
        registration_id: row.id,
        real_name: row.real_name,
        medical_conditions: row.medical_conditions,
      });
    } catch (err) {
      console.error('질병 정보 조회 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// ── 준비 현황 (A003) ──────────────────────────────────────────
// /stats 는 숫자만 준다. 준비하는 사람에게 필요한 것은 "지금 무엇이 막혀 있고
// 누구에게 연락해야 하는가"다. 준비 항목 + 국내/해외 진척 + 막힌 사람을
// 한 응답으로 묶는다(A003 D2 — 화면이 여러 엔드포인트를 조합하지 않게 한다).

// 준비 항목 상태. 화면은 색이 아니라 이 값으로 배지 문구를 고른다.
function readinessStatus(needed, available) {
  if (available === null || available === undefined) return 'idle';
  if (needed > available) return 'stop';
  if (available > 0 && needed > available * 0.8) return 'warn';
  return 'ok';
}

function daysBetween(from, to) {
  if (!from || !to) return null;
  return Math.floor((new Date(to) - new Date(from)) / 86400000);
}

router.get('/:id/readiness', requireAuth, requireProgramAdmin,
  requireScope('registration'), async (req, res) => {
  const programId = req.params.id;
  try {
    const [program] = await sql`
      SELECT id, name, location, start_date, end_date, host_country, program_type,
             registration_deadline, capacity, base_fee
      FROM programs
      WHERE id = ${programId} AND is_active = true
    `;
    if (!program) return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });

    const host = program.host_country;
    const isInternational = program.program_type === 'international';

    // 국내/해외 판정은 registrations.country 를 쓴다. 등록 화면에서 직접 고른
    // 값이라 users.region 보다 정확하다.
    const [counts] = await sql`
      SELECT
        COUNT(*)::int AS total,
        COUNT(*) FILTER (WHERE r.country IS DISTINCT FROM ${host})::int AS overseas,
        COUNT(*) FILTER (
          WHERE r.country IS DISTINCT FROM ${host} AND NOT flight_confirmed(r.arrival_flight)
        )::int AS flights_missing,
        -- 판정은 has_food_restriction(027) 하나로 모았다. 카드의 숫자와
        -- 카드를 열었을 때 나오는 명단(GET /:id/meals)이 어긋나면 안 된다.
        COUNT(*) FILTER (WHERE has_food_restriction(r.food_requirements))::int
          AS meals_restricted,
        -- 참가비 등급을 못 고른 사람. 참가비를 나중에 정하는 수양회가 많고,
        -- 그 사이에 등록한 사람은 참가비 화면을 아예 못 본다. 그 사실이
        -- 어디에도 안 보이면 아무도 모르는 채로 수양회 날이 온다.
        COUNT(*) FILTER (WHERE r.fee_tier IS NULL)::int AS fee_tier_missing,
        -- 국제 수양회의 개최국 참가자는 픽업 대상이 아니다(dispatch_engine.js
        -- isPickupExempt 와 같은 규칙). 배차판에서 빠진 사람을 여기서 계속
        -- 세면 필요 좌석이 부풀려져 밴을 과하게 잡는다.
        COUNT(*) FILTER (
          WHERE r.needs_pickup IS NOT FALSE
            AND NOT (
              ${isInternational}
              AND ${host}::text IS NOT NULL
              AND r.country IS NOT DISTINCT FROM ${host}
              AND COALESCE(r.arrival_flight->>'arrival_airport', '') = ''
              AND COALESCE(r.arrival_flight->>'scheduled_arrival', '') = ''
            )
        )::int AS pickup_needed
      FROM registrations r
      WHERE r.program_id = ${programId} AND r.cancelled_at IS NULL
    `;

    const [lodging] = await sql`
      SELECT COALESCE(SUM(capacity), 0)::int AS seats
      FROM rooms WHERE program_id = ${programId}
    `;
    const [transport] = await sql`
      SELECT COALESCE(SUM(capacity), 0)::int AS seats
      FROM transport_runs WHERE program_id = ${programId}
    `;
    const [payment] = await sql`
      SELECT
        COUNT(*) FILTER (WHERE pay.status = 'confirmed')::int AS confirmed,
        COUNT(*) FILTER (WHERE pay.status = 'pending')::int AS pending
      FROM payments pay
      JOIN registrations r ON r.id = pay.registration_id
      WHERE r.program_id = ${programId} AND r.cancelled_at IS NULL
    `;

    // 직분 분포. registrations.church_role(등록 시점 스냅샷)을 센다 —
    // users 를 보면 이후 직분이 바뀌었을 때 과거 명부가 흔들린다.
    // 미입력(NULL)은 선택 항목이므로 별도로 센다.
    const roleRows = await sql`
      SELECT COALESCE(r.church_role, 'unspecified') AS role, COUNT(*)::int AS count
      FROM registrations r
      WHERE r.program_id = ${programId} AND r.cancelled_at IS NULL
      GROUP BY 1
      ORDER BY 2 DESC
    `;

    // 단계 완료는 기존 컬럼의 채움 여부로 유추한다(A003 D3). 스텝별 완료
    // 플래그를 새로 저장하면 등록 플로우가 바뀔 때마다 동기화 부담이 생긴다.
    const cohortRows = await sql`
      SELECT
        (r.country IS NOT DISTINCT FROM ${host}) AS is_domestic,
        COUNT(*)::int AS total,
        COUNT(*) FILTER (WHERE has_registrant_name(r.real_name))::int AS personal,
        COUNT(*) FILTER (WHERE r.food_requirements IS NOT NULL)::int AS meals,
        COUNT(*) FILTER (WHERE flight_confirmed(r.arrival_flight))::int AS flight,
        COUNT(*) FILTER (WHERE ra.id IS NOT NULL)::int AS lodging,
        COUNT(*) FILTER (WHERE r.submitted)::int AS submitted,
        COUNT(DISTINCT r.country)::int AS countries
      FROM registrations r
      LEFT JOIN room_assignments ra ON ra.registration_id = r.id
      WHERE r.program_id = ${programId} AND r.cancelled_at IS NULL
      GROUP BY 1
    `;

    const cohorts = cohortRows.map((c) => ({
      kind: c.is_domestic ? 'domestic' : 'overseas',
      country: c.is_domestic ? host : null,
      countries: c.is_domestic ? null : c.countries,
      total: c.total,
      steps: {
        personal: c.personal,
        meals: c.meals,
        // 개최국 참석자는 항공편 단계를 건너뛴다 — null 은 "해당 없음"이다
        flight: c.is_domestic ? null : c.flight,
        lodging: c.lodging,
        submitted: c.submitted,
      },
    }));

    // 앞 단계부터 보고 처음 비는 곳을 stuck_at 으로 준다.
    const blocked = await sql`
      SELECT
        r.id AS registration_id, display_name(r.bible_name, r.real_name) AS name, r.country, r.branch,
        (r.country IS NOT DISTINCT FROM ${host}) AS is_domestic,
        r.updated_at,
        CASE
          WHEN NOT has_registrant_name(r.real_name) THEN 'personal'
          WHEN r.food_requirements IS NULL THEN 'meals'
          WHEN r.country IS DISTINCT FROM ${host} AND NOT flight_confirmed(r.arrival_flight) THEN 'flight'
          WHEN ra.id IS NULL THEN 'lodging'
          ELSE 'payment'
        END AS stuck_at
      FROM registrations r
      LEFT JOIN room_assignments ra ON ra.registration_id = r.id
      WHERE r.program_id = ${programId} AND r.submitted = false
        AND r.cancelled_at IS NULL
      ORDER BY r.updated_at ASC
      LIMIT 100
    `;

    const now = new Date();

    res.json({
      program: {
        id: program.id,
        name: program.name,
        location: program.location,
        start_date: program.start_date,
        end_date: program.end_date,
        host_country: host,
        registration_deadline: program.registration_deadline,
        capacity: program.capacity,
        base_fee: program.base_fee,
        // 마감일이 없으면 시작일 기준. 둘 다 없으면 null.
        d_day: daysBetween(now, program.registration_deadline ?? program.start_date),
      },
      readiness: {
        lodging: {
          status: readinessStatus(counts.total, lodging.seats),
          needed: counts.total,
          available: lodging.seats,
        },
        transport: {
          status: readinessStatus(counts.pickup_needed, transport.seats),
          needed: counts.pickup_needed,
          available: transport.seats,
        },
        flights: {
          status: counts.flights_missing === 0 ? 'ok' : 'warn',
          missing: counts.flights_missing,
          overseas_total: counts.overseas,
        },
        meals: { status: 'ok', restricted: counts.meals_restricted, total: counts.total },
        roles: {
          // 미입력이 절반을 넘으면 집계를 신뢰하기 어렵다 — 화면에서 그 점을 알린다.
          status:
            counts.total === 0
              ? 'idle'
              : (roleRows.find((r) => r.role === 'unspecified')?.count ?? 0) > counts.total / 2
                ? 'warn'
                : 'ok',
          total: counts.total,
          breakdown: Object.fromEntries(roleRows.map((r) => [r.role, r.count])),
        },
        fees: {
          status: counts.fee_tier_missing === 0 ? 'ok' : 'warn',
          missing: counts.fee_tier_missing,
          total: counts.total,
        },
        payment: {
          status: payment.pending > 0 ? 'warn' : 'ok',
          confirmed: payment.confirmed,
          pending: payment.pending,
          total: counts.total,
        },
      },
      cohorts,
      blocked: blocked.map((b) => ({
        registration_id: b.registration_id,
        name: b.name,
        country: b.country,
        branch: b.branch,
        kind: b.is_domestic ? 'domestic' : 'overseas',
        stuck_at: b.stuck_at,
        stalled_days: daysBetween(b.updated_at, now),
      })),
    });
  } catch (err) {
    console.error('준비 현황 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /programs/:id/fee-tier-backfill — 참가비를 못 고른 사람 맞추기
//
// 참가비를 나중에 정하는 수양회가 많다. 그 사이에 등록한 사람은 참가비
// 화면을 아예 못 봐서 등급이 비어 있고, 총액에도 참가비가 안 들어간다.
// 담당자가 나중에 금액을 적어도 이미 등록한 사람의 총액은 그대로다.
//
// 각자 다시 들어와 고르게 하는 것이 원칙이지만, 등급이 하나뿐이거나
// 대부분이 같은 등급이면 담당자가 한 번에 맞추는 편이 낫다.
//
// **총액은 서버가 다시 계산한다**(등급 + 투어 − 승인된 할인).
// registrations.js 의 식과 같아야 한다 — 다르면 이 버튼을 누른 사람만
// 다른 금액이 된다.
router.post('/:id/fee-tier-backfill', requireAuth, requireProgramAdmin,
  requireScope('ledger'), async (req, res) => {
  const tier = req.body?.tier === 'premium' ? 'premium' : 'basic';
  try {
    const [program] = await sql`
      SELECT fee_basic, fee_premium FROM programs
      WHERE id = ${req.params.id} AND is_active = true
    `;
    if (!program) return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });

    // 금액이 없는 등급으로는 맞출 수 없다. 그대로 두면 전원이 0원이 된다.
    const fee = tier === 'basic' ? program.fee_basic : program.fee_premium;
    if (fee === null || fee === undefined) {
      return res.status(422).json({
        code: 'FEE_NOT_SET',
        error: '그 등급의 참가비가 정해져 있지 않습니다',
      });
    }

    const rows = await sql`
      UPDATE registrations r SET
        fee_tier = ${tier},
        updated_at = NOW()
      WHERE r.program_id = ${req.params.id}
        -- 이미 고른 사람은 건드리지 않는다. 고급을 고른 사람을 기본으로
        -- 내리면 그 사람은 자기가 왜 싸졌는지 모른다.
        AND r.fee_tier IS NULL
      RETURNING r.id
    `;
    // 총액은 저장 경로와 같은 함수로 다시 센다. 예전에는 여기에 SQL 로
    // 식을 따로 적었는데, 숙박비(064)와 어린이 참가비(073)가 거기서 빠졌다 —
    // 식이 두 벌이면 한쪽만 고쳐진다.
    for (const r of rows) {
      await recountRegistrationTotal(r.id);
    }
    console.log(
      `[FEE] 등급 일괄 지정 | programId=${req.params.id} tier=${tier} count=${rows.length}`,
    );
    res.json({ updated: rows.length, tier });
  } catch (err) {
    console.error('참가비 등급 일괄 지정 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /programs/:id/meals — 식사 제한 명단 (준비 현황 카드를 열면 나온다)
//
// 주방에 넘길 목록이다. 준비 현황 카드의 숫자와 같은 판정
// (has_food_restriction, 027)을 쓴다 — 두 곳에 각각 적으면 반드시 어긋난다.
//
// 공동 관리자도 봐야 한다. 식단은 주방·구매 담당이 챙기는 일이지 수양회를
// 만든 사람만의 일이 아니다. 그래서 requireLeader 가 아니라
// requireProgramAdmin 이다.
router.get('/:id/meals', requireAuth, requireProgramAdmin,
  requireScope('registration'), async (req, res) => {
  const programId = req.params.id;
  try {
    const [program] = await sql`
      SELECT id, name, location, start_date, end_date
      FROM programs WHERE id = ${programId} AND is_active = true
    `;
    if (!program) return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });

    // 제출 여부로 거르지 않는다. 아직 제출하지 않았어도 못 먹는 것은 못 먹는다.
    const people = await sql`
      SELECT r.id, r.real_name, r.bible_name, r.country, r.branch, r.gender, r.age,
             r.food_requirements, r.skips_breakfast, r.submitted
      FROM registrations r
      WHERE r.program_id = ${programId} AND r.cancelled_at IS NULL
        AND has_food_restriction(r.food_requirements)
      ORDER BY r.country NULLS LAST, r.real_name
    `;

    // 먹는 입의 수다. **등록할 수 없는 동반자도 먹는다(069).**
    //
    // 아기까지 셀지는 주방에서 정할 일이지만, 우리가 안 세어 주면 담당자는
    // 그 사람들이 있다는 것조차 모른다. 그래서 등록 인원과 동반 인원을
    // 따로 준다 — 합쳐 버리면 "스물둘" 이 몇 인분인지 알 수 없다.
    const [counts] = await sql`
      SELECT
        COUNT(*)::int AS total,
        COUNT(*) FILTER (WHERE r.skips_breakfast)::int AS skips_breakfast
      FROM registrations r
      WHERE r.program_id = ${programId} AND r.cancelled_at IS NULL
    `;

    res.json({
      program: {
        id: program.id,
        name: program.name,
        location: program.location,
        start_date: program.start_date,
        end_date: program.end_date,
      },
      total: counts.total,
      // 자기 계정으로도 등록한 동반자는 위 total 에 이미 들었다(companion_cover.js).
      companions: await jointCompanionHeadcount(programId),
      skips_breakfast: counts.skips_breakfast,
      people: people.map((p) => ({
        // 참가자 화면의 "식사" 보기가 이 id 로 명단의 줄을 고른다(2026-11).
        // 판정(has_food_restriction)은 여기 한 곳에만 둔다.
        id: p.id,
        real_name: p.real_name,
        bible_name: p.bible_name,
        country: p.country,
        branch: p.branch,
        gender: p.gender,
        age: p.age,
        food_requirements: p.food_requirements,
        skips_breakfast: p.skips_breakfast,
        submitted: p.submitted,
      })),
    });
  } catch (err) {
    console.error('식사 제한 명단 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /programs/:id/option-signups - 투어별 신청자 (참가자도 볼 수 있음)
//
// 같이 갈 사람이 누구인지 알고 고르고 싶다는 요청이다. 위의 tour-signups 를
// 그대로 열지 않는 이유는 그쪽이 **담당자용**이라서다 — 성별·나이·제출 여부가
// 들어 있고, 그것은 남에게 보일 것이 아니다. 여기서는 이름과 소속만 준다.
//
// **그 수양회에 등록한 사람에게만** 보인다. 로그인만 하면 누구나 볼 수 있게
// 하면, 이 서버는 사람 명단을 나눠 주는 곳이 된다.
router.get('/:id/option-signups', requireAuth, async (req, res) => {
  const programId = req.params.id;
  try {
    const [mine] = await sql`
      SELECT 1 FROM registrations
       WHERE program_id = ${programId} AND user_id = ${req.user.userId}
       LIMIT 1
    `;
    const scopes = await scopesFor(programId, req.user.userId, req.user.role);
    if (!mine && scopes === false) {
      return res.status(403).json({ error: '이 수양회에 등록하신 분만 보실 수 있습니다' });
    }

    const rows = await sql`
      SELECT o.id AS option_id, r.real_name, r.bible_name, r.country, r.branch
        FROM program_options o
        JOIN registrations r
          ON r.program_id = ${programId} AND o.id = ANY(r.selected_options)
       WHERE o.program_id = ${programId} AND o.is_active = true
         AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
       ORDER BY r.country NULLS LAST, r.real_name
    `;
    // 함께 등록한 동반자도 한 사람이다(2026-12) — 대표자의 투어에 무조건
    // 같이 간다. 빼면 "신청한 사람 (n)" 이 담당자 화면보다 적게 나온다.
    // 이름 옆에 누구와 오는지만 붙인다. 나이 등은 주지 않는다.
    // 자기 계정으로도 등록한 동반자 줄은 빼고 센다 — 그 사람은 자기 등록으로
    // 이미 셌다(companion_cover.js). 안 빼면 투어 인원이 두 번 든다.
    const coveredIds = [...(await coveredCompanionIds(req.params.id))];
    const companions = await sql`
      SELECT o.id AS option_id, c.real_name,
             display_name(r.bible_name, r.real_name) AS primary_name,
             r.country, r.branch
        FROM program_options o
        JOIN registrations r
          ON r.program_id = ${programId} AND o.id = ANY(r.selected_options)
        JOIN companions c
          ON c.registration_id = r.id AND c.registers_separately = false
         AND NOT (c.id = ANY(${coveredIds}::uuid[]))
       WHERE o.program_id = ${programId} AND o.is_active = true
         AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
       ORDER BY c.created_at
    `;

    const byOption = {};
    for (const p of rows) {
      (byOption[p.option_id] ??= []).push({
        realName: p.real_name,
        bibleName: p.bible_name,
        country: p.country,
        branch: p.branch,
      });
    }
    for (const c of companions) {
      (byOption[c.option_id] ??= []).push({
        realName: `${c.real_name} (${c.primary_name})`,
        bibleName: null,
        country: c.country,
        branch: c.branch,
      });
    }
    res.json(byOption);
  } catch (err) {
    console.error('투어 신청자 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /programs/:id/tour-flights — 투어 때 오가는 비행기, 날짜·편별로 (081)
//
// 담당자의 "공항 이동 일정" 화면. 투어 날 아침 공항 배차와 돌아오는 날
// 밤 픽업을 편 단위로 잡으려면, 누가 어느 편인지가 한눈에 보여야 한다.
// 묶는 규칙과 "아직 안 적은 사람" 의 기준은 services/tour_flights.js 에 있다.
router.get(
  '/:id/tour-flights',
  requireAuth,
  requireProgramAdmin,
  requireScope('transport', 'registration'),
  async (req, res) => {
    const programId = req.params.id;
    try {
      // 자기 계정으로도 등록한 동반자 줄은 빼고 센다 — 그 사람은 자기 등록으로
      // 이미 셌다(companion_cover.js). 안 빼면 투어 인원이 두 번 든다.
      const coveredIds = [...(await coveredCompanionIds(req.params.id))];
      const tours = await sql`
        SELECT id, name, name_i18n, start_date, end_date
          FROM program_options
         WHERE program_id = ${programId} AND is_active = true
         ORDER BY start_date NULLS LAST, name
      `;
      const rows = await sql`
        SELECT r.id AS registration_id,
               display_name(r.bible_name, r.real_name) AS name,
               r.selected_options, r.tour_flights, r.home_from_tour,
               r.departure_flight,
               COALESCE((
                 SELECT json_agg(json_build_object('tour_ids', c.tour_ids))
                   FROM companions c
                  WHERE c.registration_id = r.id AND c.registers_separately = false
                    AND NOT (c.id = ANY(${coveredIds}::uuid[]))
               ), '[]'::json) AS companions
          FROM registrations r
         WHERE r.program_id = ${programId}
           AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
           AND EXISTS (
             SELECT 1 FROM program_options o
              WHERE o.program_id = ${programId} AND o.is_active = true
                AND o.id = ANY(r.selected_options))
         ORDER BY r.real_name
      `;
      res.json({ tours, ...tourMovements(rows) });
    } catch (err) {
      console.error('투어 항공편 조회 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

// GET /programs/:id/tour-signups - 투어별 신청 상황 (담당자 전용)
//
// 대시보드의 "등록 완료" 카드를 대신한다. 완료 여부는 참가자 표 안에서
// 한 사람씩 보이므로 카드 하나를 통째로 쓸 일이 아니었고, 담당자가 정작
// 급히 알아야 하는 것은 **어느 투어가 얼마나 찼는가** 였다.
//
// 신청자가 없는 투어도 함께 준다. 아무도 신청하지 않은 투어가 목록에서
// 사라지면, 그것이야말로 담당자가 봐야 할 상황인데 보이지 않는다.
router.get(
  '/:id/tour-signups',
  requireAuth,
  requireProgramAdmin,
  requireScope('registration'),
  async (req, res) => {
    const programId = req.params.id;
    try {
      const [program] = await sql`
        SELECT id, name, location, start_date, end_date, currency
        FROM programs WHERE id = ${programId} AND is_active = true
      `;
      if (!program) {
        return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });
      }

      const options = await sql`
        SELECT id, name, cost, start_date, end_date, capacity,
               signup_deadline, contact_name
        FROM program_options
        WHERE program_id = ${programId} AND is_active = true
        ORDER BY start_date NULLS LAST, name
      `;

      // 신청자. 제출 여부로 거르지 않는다 — 아직 제출하지 않았어도 자리는
      // 잡아 둔 것이고, 담당자는 그 사람을 챙겨야 한다. 대신 완료 여부를
      // 함께 줘서 표에서 구분한다.
      const people = await sql`
        SELECT o.id AS option_id,
               r.id AS registration_id,
               r.real_name, r.bible_name, r.country, r.branch,
               r.gender, r.age, r.submitted
        FROM program_options o
        JOIN registrations r
          ON r.program_id = ${programId} AND o.id = ANY(r.selected_options)
        WHERE o.program_id = ${programId} AND o.is_active = true
          AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
        ORDER BY r.country NULLS LAST, r.real_name
      `;
      // 함께 등록한 동반자 — 대표자의 투어에 무조건 같이 간다(2026-12).
      // 버스 좌석·입장권은 사람 수로 잡는다.
      // 자기 계정으로도 등록한 동반자 줄은 빼고 센다 — 그 사람은 자기 등록으로
      // 이미 셌다(companion_cover.js). 안 빼면 투어 인원이 두 번 든다.
      const coveredIds = [...(await coveredCompanionIds(req.params.id))];
      const companions = await sql`
        SELECT o.id AS option_id, r.id AS registration_id,
               c.real_name, display_name(r.bible_name, r.real_name) AS primary_name,
               r.country, r.branch, c.gender, c.age, r.submitted
        FROM program_options o
        JOIN registrations r
          ON r.program_id = ${programId} AND o.id = ANY(r.selected_options)
        JOIN companions c ON c.registration_id = r.id
        WHERE o.program_id = ${programId} AND o.is_active = true
          AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
          AND c.registers_separately = false
          AND NOT (c.id = ANY(${coveredIds}::uuid[]))
        ORDER BY c.created_at
      `;
      for (const c of companions) {
        people.push({
          ...c,
          bible_name: null,
          real_name: `${c.real_name} (${c.primary_name})`,
          is_companion: true,
        });
      }

      const byOption = new Map();
      for (const p of people) {
        if (!byOption.has(p.option_id)) byOption.set(p.option_id, []);
        byOption.get(p.option_id).push({
          registration_id: p.registration_id,
          real_name: p.real_name,
          bible_name: p.bible_name,
          country: p.country,
          branch: p.branch,
          gender: p.gender,
          age: p.age,
          submitted: p.submitted,
          is_companion: p.is_companion === true,
        });
      }

      res.json({
        program: {
          id: program.id,
          name: program.name,
          location: program.location,
          start_date: program.start_date,
          end_date: program.end_date,
          currency: program.currency,
        },
        tours: options.map((o) => {
          const list = byOption.get(o.id) ?? [];
          return {
            id: o.id,
            name: o.name,
            cost: o.cost,
            start_date: o.start_date,
            end_date: o.end_date,
            capacity: o.capacity,
            signup_deadline: o.signup_deadline,
            contact_name: o.contact_name,
            signup_count: list.length,
            submitted_count: list.filter((x) => x.submitted).length,
            // 정원이 없으면 잔여도 없다. 0 으로 주면 "다 찼다"로 읽힌다.
            remaining: o.capacity == null
              ? null
              : Math.max(0, o.capacity - list.length),
            people: list,
          };
        }),
      });
    } catch (err) {
      console.error('투어 신청 상황 조회 오류:', err);
      res.status(500).json({ error: '서버 오류' });
    }
  },
);

export default router;
