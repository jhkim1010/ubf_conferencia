import { Router } from 'express';
import { sql } from '../db.js';
import { hotelNights, chargeableNights } from '../services/hotel_nights.js';
import { hotelChoiceOk } from '../services/hotel_choice.js';
import { registrationTotal } from '../services/registration_total.js';
import { bedsNeeded, toursCostOf } from '../services/companion_role.js';
import { resolveHotelChoice, normalizeNights } from '../services/hotel.js';
import { requireAuth } from '../middleware/auth.js';
import { notifyProgramAdmins } from '../services/telegram.js';
import { cancelRegistration, logCancelEvent } from '../services/registration_cancel.js';
import { normalizeCancelReason, normalizeCancelReasonCode } from '../services/cancel_reason.js';
import { coverOf, coveredCompanionIds } from '../services/companion_cover.js';
import { normalizeTourFlights } from '../services/tour_flights.js';
import { fillSameFlightLater } from '../services/same_flight_fill.js';

const router = Router();

// GET /registrations/mine - 내가 적은 등록들 (첫 화면 카드, 082)
//
// 첫 화면에서 "내 수양회" 를 보여 주고, 거기서 바로 고치거나 취소하게 한다.
// 예전에는 취소가 등록 확인 화면 맨 아래에만 있어 아무도 찾지 못했다.
// 이름도 안 적은 채 열어만 본 등록은 뺀다 — 시작한 적 없는 것이다.
router.get('/mine', requireAuth, async (req, res) => {
  try {
    const rows = await sql`
      SELECT r.id AS registration_id, r.program_id,
             p.name AS program_name,
             p.location, p.start_date, p.end_date, p.currency,
             -- 조·숙소를 공개했는가(091). 공개됐으면 이틀 전이 아니어도 홈에 보인다.
             (p.assignments_published_at IS NOT NULL) AS assignments_published,
             r.submitted, r.total_cost,
             1 + (SELECT COUNT(*) FROM companions c
                   WHERE c.registration_id = r.id
                     AND c.registers_separately = false)::int AS heads,
             r.cancelled_at, r.cancel_reason, r.cancel_reason_code,
             (r.cancelled_by IS NOT DISTINCT FROM r.user_id) AS cancelled_by_self,
             r.refunded_at, r.refunded_amount,
             json_build_object('status', pay.status, 'amount', pay.amount) AS payment
        FROM registrations r
        JOIN programs p ON p.id = r.program_id
        LEFT JOIN payments pay ON pay.registration_id = r.id
       WHERE r.user_id = ${req.user.userId}
         AND COALESCE(TRIM(r.real_name), '') <> ''
       ORDER BY p.start_date DESC NULLS LAST
       LIMIT 20
    `;
    res.json(rows);
  } catch (err) {
    console.error('내 등록 목록 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /registrations/:programId/me - 내 등록 정보 조회
router.get('/:programId/me', requireAuth, async (req, res) => {
  try {
    const [registration] = await sql`
      SELECT r.*,
        json_build_object(
          'status', pay.status,
          'amount', pay.amount,
          'receipt_image_url', pay.receipt_image_url
        ) AS payment
      FROM registrations r
      LEFT JOIN payments pay ON pay.registration_id = r.id
      WHERE r.program_id = ${req.params.programId}
        AND r.user_id = ${req.user.userId}
    `;

    if (!registration) return res.json(null);
    // 대표자가 이 사람을 동반자로 함께 등록했으면 돈은 대표자가 낸다
    // (companion_cover.js). 화면이 "○○ 님 등록에서 함께 냅니다" 라고 적는다.
    const cover = await coverOf(registration.id);
    res.json({ ...registration, covered_by: cover?.primaryName ?? null });
  } catch (err) {
    console.error('등록 정보 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// PUT /registrations/:programId/me - 등록 정보 저장 (upsert)
router.put('/:programId/me', requireAuth, async (req, res) => {
  const {
    country, branch, realName, bibleName, gender, age,
    arrivalFlight, departureFlight,
    foodRequirements, medicalConditions, skipsBreakfast,
    selectedOptions, roommatePreference,
    volunteerResources, volunteerNote,
    fcmToken,
    feeTier, discountRequested, discountOptionKey, discountReason,
    studyLanguage, studyLanguages,
    phone, hotelOptionKey, hotelNightsBefore, hotelNightsAfter,
    hotelBeforeSelf, hotelAfterSelf,
    needsPickup, pickupFrom,
    tourFlights, homeFromTour,
  } = req.body;

  // 말씀 공부 언어. 참석자가 직접 고른 값이다 — 앱 표시 언어나 국가로 유추하면
  // 틀린다(아르헨티나 한인 2세, 스페인어권 한국인 선교사 둘 다 흔하다).
  // ISO 639-1 두 글자만 받는다. 아니면 안 보낸 것으로 본다.
  const oneLang = (v) =>
    typeof v === 'string' && /^[a-z]{2}$/.test(v.trim().toLowerCase())
      ? v.trim().toLowerCase()
      : null;

  // 두세 언어를 하는 사람이 흔하다(034). 고른 순서를 지키되 중복은 없앤다 —
  // **첫 번째가 주 언어**이고, 성경공부 팀은 그것으로 갈린다.
  const langList = Array.isArray(studyLanguages)
    ? [...new Set(studyLanguages.map(oneLang).filter(Boolean))].slice(0, 4)
    : null;

  // 목록을 보냈으면 그 첫 번째가 주 언어다. 예전 앱은 studyLanguage 하나만
  // 보내므로 그때는 그것을 쓴다.
  const studyLang = langList?.[0] ?? oneLang(studyLanguage);

  try {
    const [program] = await sql`
      SELECT id, name, fee_basic, fee_premium, discount_options, host_country,
             hotel_options, start_date, end_date,
             -- 어린이 참가비 구간(073). registrationTotal 이 그대로 읽는다.
             fee_child_age_min, fee_child_age_max, fee_child_rate
      FROM programs WHERE id = ${req.params.programId} AND is_active = true
    `;
    if (!program) return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });

    // 등록자가 고른 등급은 그 수양회가 실제로 제공하는 것이어야 한다.
    // 금액이 NULL 인 등급은 제공하지 않는다는 뜻이다(018 참조).
    let tier = feeTier === 'basic' || feeTier === 'premium' ? feeTier : null;
    if (tier === 'basic' && program.fee_basic === null) tier = null;
    if (tier === 'premium' && program.fee_premium === null) tier = null;

    // 할인 신청. 담당자 전용 필드(status/amount/note)는 본문에서 받지 않는다.
    // 등록자가 스스로 승인 상태나 금액을 정할 수 있으면 신청 자체가 무의미해진다.
    // 할인은 **개최국에서 오는 사람만** 신청할 수 있다. 할인 항목은 "1일만
    // 참석" 처럼 현지에서 오가는 사람을 전제로 만들어지기 때문이다.
    //
    // 판정은 registrations.country 와 programs.host_country 를 맞춰 본다 —
    // 준비 현황·봉사 자격이 이미 쓰는 기준이라 여기서만 다르게 볼 이유가 없다.
    // 지역 수양회는 host_country 가 없다. 그때는 참가자가 모두 같은 나라
    // 사람이므로 제한하지 않는다.
    const host = program.host_country;
    const isDomestic = !host || (!!country && country === host);

    const offered = Array.isArray(program.discount_options) ? program.discount_options : [];
    const requested = discountRequested
      ? offered.find((o) => o.key === discountOptionKey) ?? null
      : null;

    // 자격이 없으면 신청을 **떨어뜨린다. 저장 자체를 막지 않는다.**
    //
    // 처음에는 422 로 거절했다. 그런데 자격은 나중에 바뀐다 — 참석자가 국가를
    // 고쳐 적거나 관리자가 개최국을 바꾸면, 예전에 신청해 둔 할인이 남은 채
    // 자격만 사라진다. 그때부터 그 사람은 **이름 한 글자도 저장할 수 없다.**
    // 화면에는 할인 항목이 아예 안 보이므로 스스로 취소할 방법도 없다.
    // 에뮬레이터로 흐름을 따라가다 실제로 이 상태에 갇혔다.
    //
    // 떨어뜨려도 "신청한 줄 알고 기다리는" 일은 없다. 화면이 항목 대신
    // 이유를 보여주고, 조회하면 신청이 없는 상태 그대로 돌아온다.
    const picked = isDomestic ? requested : null;
    const wantsDiscount = !!picked;

    // 수양회 전후 숙박(028). 할인과 방향이 반대다 — **외국에서 오는 사람만**
    // 고른다. 개최국 사람은 전후에 집으로 간다.
    //
    // 자격이 없거나 없는 등급을 보내오면 조용히 떨어뜨린다(services/hotel.js).
    // 422 로 막으면 자격을 잃은 사람이 아무것도 저장할 수 없게 된다.
    const hotel = resolveHotelChoice({
      options: program.hotel_options,
      hostCountry: host,
      country,
      optionKey: hotelOptionKey,
      nightsBefore: hotelNightsBefore,
      nightsAfter: hotelNightsAfter,
    });
    // 숙박 칸을 아예 안 보낸 저장(임시저장 등)은 기존 선택을 건드리지 않는다.
    // 보냈다면 비우는 것도 뜻이 있으므로 그대로 반영한다.
    const sentHotel = ['hotelOptionKey', 'hotelNightsBefore', 'hotelNightsAfter']
      .some((k) => Object.prototype.hasOwnProperty.call(req.body, k));

    // 기존 등록 여부 확인 (수정인지 신규인지 구분)
    const [existing] = await sql`
      SELECT id, discount_option_key, discount_status, discount_amount, discount_note,
             hotel_before_self, hotel_after_self, tour_flights, home_from_tour
      FROM registrations
      WHERE program_id = ${req.params.programId} AND user_id = ${req.user.userId}
    `;
    const isUpdate = !!existing;

    // 이미 담당자가 판단한 건은 그대로 둔다. 단 고른 항목이 바뀌면
    // 판단의 전제가 달라진 것이므로 다시 '신청' 상태로 되돌린다.
    let discountStatus = null;
    let discountAmount = null;
    let discountNote = null;
    if (wantsDiscount) {
      const sameChoice = existing?.discount_option_key === picked.key;
      if (sameChoice && existing?.discount_status) {
        discountStatus = existing.discount_status;
        discountAmount = existing.discount_amount;
        discountNote = existing.discount_note;
      } else {
        // 판단의 전제가 바뀌었으므로 확정 금액과 메모도 함께 무효화한다.
        discountStatus = 'requested';
      }
    }

    // 합계는 **서버가 계산한다.** 클라이언트가 보낸 totalCost 는 쓰지 않는다.
    //
    // 두 가지 이유다. 첫째, 앱이 보내던 값은 투어 옵션만 더하고 참가비 등급을
    // 빼먹어서 요약 화면은 U$320 인데 DB 에는 0 이 저장됐다 — 관리자 대시보드와
    // CSV 가 0 으로 나갔다. 둘째, 낼 금액을 클라이언트가 정하게 두면 안 된다.
    //
    // 승인된 할인만 뺀다. 신청 중인 금액을 미리 빼면 아직 결정되지 않은 감액이
    // 확정된 것처럼 장부에 남는다.
    // **등급을 안 고른 사람도 기본 참가비를 낸다.** 예전에는 0 으로 두어,
    // 등급 화면을 지나치기만 한 사람의 낼 돈이 0 이 됐다 — 운영 명단 열둘 중
    // 여섯이 그랬다. 참가비를 안 내는 참가자는 없다.

    // 같은 투어를 두 번 담지 않는다. 화면이 잘못 보내도 여기서 정리한다 —
    // 운영에 같은 투어가 세 번 들어간 등록이 있었다.
    const picked_ids = Array.isArray(selectedOptions)
      ? [...new Set(selectedOptions.filter((v) => typeof v === 'string'))]
      : [];
    // **그만둔 투어에는 값을 매기지 않는다(is_active).**
    //
    // 담당자가 투어를 목록에서 빼면 그 옵션은 is_active = false 가 되고
    // 참가자 화면에서 사라진다. 그런데 이미 신청한 사람의 selected_options
    // 에는 그 id 가 남고, 여기서 걸러내지 않으면 **보이지도 않는 투어에 값이
    // 계속 매겨진다.** 운영에서 한 분이 이과수 투어에 두 번 값을 물고
    // 있었다 — 담당자가 이름을 고치면서(Carata → Catarata) 새 옵션이 생겼고
    // 옛 것이 선택에 남았는데, 본인은 그것이 붙어 있는 줄도 몰랐다.
    //
    // 화면에 안 보이는 것은 값도 안 매긴다. 남은 id 자체를 지우는 것은
    // 따로 한다(scripts/prune-dead-tour-choices.js) — 여기서 지우면 담당자가
    // 실수로 껐다 켜는 사이에 저장한 사람의 신청이 영영 사라진다.
    // 투어마다 값을 따로 받는다 — 함께 가는 동반자 수가 투어마다 다르다(080).
    const pickedTours = picked_ids.length
      ? await sql`
          SELECT id, cost
            FROM program_options
           WHERE program_id = ${req.params.programId}
             AND id = ANY(${picked_ids})
             AND is_active = true`
      : [];

    const approvedDiscount =
      discountStatus === 'approved' ? Number(discountAmount ?? 0) : 0;

    // ── 수양회 전후 호텔 (060) ──────────────────────────────
    //
    // **박수를 묻지 않고 비행 일정에서 낸다.** 물어보면 둘이 어긋나고,
    // 어긋나면 어느 쪽이 맞는지 아무도 모른다.
    //
    // 신청한 투어의 끝날까지는 이미 묵는 것으로 본다.
    const tours = picked_ids.length
      ? (
          await sql`
            SELECT end_date AS end, includes_lodging AS "includesLodging",
                   est_lodging_cost AS "estLodgingCost"
              FROM program_options
             WHERE program_id = ${req.params.programId}
               AND id = ANY(${picked_ids}) AND end_date IS NOT NULL`
        )
      : [];
    const flightStay = hotelNights({
      start: program.start_date,
      end: program.end_date,
      arrival: arrivalFlight?.scheduled_arrival,
      departure: departureFlight?.scheduled_departure,
      tours,
    });

    // 박수는 비행 일정에서 낸다(060) — 물어보면 둘이 어긋나고, 어긋나면
    // 어느 쪽이 맞는지 아무도 모른다.
    //
    // **비행 일정이 없는 사람은 그렇게 낼 수가 없다(066).** 개최국에서
    // 버스나 차로 오시는 분들이다. 그분들에게는 항공편 화면을 아예 안
    // 보여주므로 물어볼 것도 없고, 그래서 적어 낸 박수를 그대로 쓴다.
    // 이렇게 갈라 두면 비행기를 타는 사람의 값은 예전 그대로다.
    //
    // **"일정이 없다" 와 "일정을 보니 0박이다" 는 다르다.** 박수가 0 인지로
    // 가르면, 수양회 끝나는 날 떠나는 사람(정말 0박)의 값이 예전에 적어 둔
    // 숫자로 되살아난다. 그래서 날짜가 하나라도 있는지로 가른다.
    const hasFlightDates = !!(
      arrivalFlight?.scheduled_arrival || departureFlight?.scheduled_departure
    );
    const stay = hasFlightDates
      ? flightStay
      : {
          before: normalizeNights(hotelNightsBefore),
          after: normalizeNights(hotelNightsAfter),
          nights:
            normalizeNights(hotelNightsBefore) +
            normalizeNights(hotelNightsAfter),
        };

    // 낼 돈은 services/registration_total.js 한 곳에서 낸다.
    //
    // **전후 숙박비도 여기 들어간다(064).** 주최가 방을 잡고 받아서 호텔에
    // 내므로 참가자가 호텔에 직접 내는 돈이 아니다. 박수는 참가자가 보낸
    // 값이 아니라 비행 일정에서 낸 stay 를 쓴다 — DB 에 남는 것도 그것이다.
    // 전후 숙박을 함께 쓰는 사람 수(069). 본인 한 사람에, 등록할 수 없는
    // 동반자 중 **침대를 쓰는** 사람을 더한다. 보호자와 같이 자는 아기는
    // 방값이 안 붙는다 — 침대를 안 쓰기 때문이다.
    // 줄을 그대로 가져온다. 침대 수와 어린이 참가비(073)를 둘 다 여기서
    // 내는데, 세는 규칙은 services/companion_role.js 한 곳에 있다.
    const companions = existing
      ? await sql`
          SELECT age, registers_separately, occupies_bed, fee_share, tour_ids
            FROM companions WHERE registration_id = ${existing.id}`
      : [];

    // 수양회 앞·뒤 숙소를 스스로 해결하는가(074·075). 그 밤들에는 값을
    // 안 매긴다. 안 보낸 저장(예전 앱·임시저장)은 저장된 값을 따른다 —
    // 거기서 false 로 보면 스스로 해결한다고 한 사람에게 조용히 숙박비가
    // 다시 붙는다.
    const sent = (k) => Object.prototype.hasOwnProperty.call(req.body, k);
    const beforeSelf = sent('hotelBeforeSelf')
      ? hotelBeforeSelf === true
      : existing?.hotel_before_self === true;
    const afterSelf = sent('hotelAfterSelf')
      ? hotelAfterSelf === true
      : existing?.hotel_after_self === true;
    const billedNights = chargeableNights({ ...stay, beforeSelf, afterSelf });

    // 투어 때 타는 비행기(081). 안 보낸 저장(예전 앱)은 저장된 값을 따른다.
    // 보냈든 안 보냈든 **지금 고른 투어로 다시 다듬는다** — 투어를 뺐는데
    // "이과수 가는 편" 이 남으면 담당자가 그 사람을 공항에 태우러 간다.
    const homeFromTourVal = sent('homeFromTour')
      ? homeFromTour === true
      : existing?.home_from_tour === true;
    const tourFlightsVal = normalizeTourFlights(
      sent('tourFlights') ? tourFlights : (existing?.tour_flights ?? []),
      { tourIds: picked_ids, homeFromTour: homeFromTourVal },
    );
    // 남은 밤을 전부 스스로 해결하면 우리가 잡을 방이 없다. 등급이 남아
    // 있으면 값은 0 인데 명단에는 등급이 찍혀, 담당자가 그 사람 방을
    // 잡는다. 화면도 비우지만 화면만 믿을 수는 없다.
    const hotelKey =
      (beforeSelf || afterSelf) && billedNights === 0 ? null : hotel.key;

    const { total: computedTotal } = registrationTotal({
      tier,
      feeBasic: program.fee_basic,
      feePremium: program.fee_premium,
      // 투어마다 한 사람 값 × (본인 + 그 투어에 가는 동반자)(080).
      optionsCost: toursCostOf({ options: pickedTours, companions }),
      hotelOptions: program.hotel_options,
      hotelKey,
      hotelNights: billedNights,
      hotelPeople: 1 + bedsNeeded(companions),
      approvedDiscount,
      companions,
      program,
    });

    const [registration] = await sql`
      INSERT INTO registrations (
        program_id, user_id, country, branch, real_name, bible_name,
        gender, age, phone, arrival_flight, departure_flight,
        food_requirements, medical_conditions, skips_breakfast,
        selected_options, roommate_preference,
        volunteer_resources, volunteer_note,
        total_cost, fcm_token,
        fee_tier, discount_requested, discount_option_key,
        discount_option_label, discount_option_labels, discount_reason, discount_status,
        discount_amount, discount_note, study_language, study_languages,
        hotel_option_key, hotel_nights_before, hotel_nights_after,
        hotel_before_self, hotel_after_self,
        needs_pickup, pickup_from,
        tour_flights, home_from_tour
      )
      VALUES (
        ${req.params.programId}, ${req.user.userId},
        ${country ?? null}, ${branch ?? null},
        ${realName ?? null}, ${bibleName ?? null},
        ${gender ?? null}, ${age ?? null},
        ${phone ?? null},
        ${arrivalFlight ? JSON.stringify(arrivalFlight) : null},
        ${departureFlight ? JSON.stringify(departureFlight) : null},
        ${foodRequirements ?? null},
        ${medicalConditions ?? null},
        ${skipsBreakfast ?? false},
        ${picked_ids},
        ${roommatePreference ?? null},
        ${volunteerResources ?? []},
        ${volunteerNote ?? null},
        ${computedTotal},
        ${fcmToken ?? null},
        ${tier},
        ${wantsDiscount},
        ${picked?.key ?? null},
        ${picked?.label ?? null},
        ${picked ? JSON.stringify(picked.labels ?? {}) : null},
        ${wantsDiscount ? (discountReason ?? null) : null},
        ${discountStatus},
        ${discountAmount},
        ${discountNote},
        ${studyLang},
        ${langList ?? (studyLang ? [studyLang] : [])},
        ${hotelKey},
        ${stay.before},
        ${stay.after},
        ${beforeSelf},
        ${afterSelf},
        ${needsPickup !== false},
        ${pickupFrom?.toString().trim() || null},
        ${JSON.stringify(tourFlightsVal)},
        ${homeFromTourVal && picked_ids.length > 0}
      )
      ON CONFLICT (program_id, user_id)
      DO UPDATE SET
        country = EXCLUDED.country,
        branch = EXCLUDED.branch,
        real_name = EXCLUDED.real_name,
        bible_name = EXCLUDED.bible_name,
        gender = EXCLUDED.gender,
        age = EXCLUDED.age,
        phone = EXCLUDED.phone,
        arrival_flight = EXCLUDED.arrival_flight,
        departure_flight = EXCLUDED.departure_flight,
        food_requirements = EXCLUDED.food_requirements,
        medical_conditions = EXCLUDED.medical_conditions,
        skips_breakfast = EXCLUDED.skips_breakfast,
        selected_options = EXCLUDED.selected_options,
        roommate_preference = EXCLUDED.roommate_preference,
        volunteer_resources = EXCLUDED.volunteer_resources,
        volunteer_note = EXCLUDED.volunteer_note,
        total_cost = EXCLUDED.total_cost,
        fcm_token = EXCLUDED.fcm_token,
        fee_tier = EXCLUDED.fee_tier,
        discount_requested = EXCLUDED.discount_requested,
        discount_option_key = EXCLUDED.discount_option_key,
        discount_option_label = EXCLUDED.discount_option_label,
        discount_option_labels = EXCLUDED.discount_option_labels,
        discount_reason = EXCLUDED.discount_reason,
        discount_status = EXCLUDED.discount_status,
        discount_amount = EXCLUDED.discount_amount,
        discount_note = EXCLUDED.discount_note,
        -- 안 보냈으면 지우지 않는다. 이 화면을 안 거치는 저장(임시저장 등)이
        -- 참석자가 고른 언어를 날려 버리면 배정이 통째로 어긋난다.
        study_language = COALESCE(EXCLUDED.study_language, registrations.study_language),
        -- 안 보냈으면 지우지 않는다. 이 화면을 안 거치는 저장(임시저장 등)이
        -- 골라 둔 언어를 날려 버리면 배정이 통째로 어긋난다.
        study_languages = CASE WHEN ${langList !== null}
          THEN EXCLUDED.study_languages ELSE registrations.study_languages END,
        -- 담당자가 채운 언어(089)를 참가자가 **바꿨을 때만** 본인 선택으로
        -- 돌린다. 앱은 저장할 때 지금 값을 그대로 다시 보내므로, 같은 값이
        -- 오는 것만으로는 본인이 골랐다고 볼 수 없다. (SET 안의
        -- registrations.* 는 고치기 전 값이다.)
        study_language_auto = CASE
          WHEN ${langList !== null}
               AND EXCLUDED.study_languages IS DISTINCT FROM registrations.study_languages
          THEN false ELSE registrations.study_language_auto END,
        hotel_option_key = CASE WHEN ${sentHotel}
          THEN EXCLUDED.hotel_option_key ELSE registrations.hotel_option_key END,
        -- 박수는 사람이 적는 것이 아니라 비행 일정에서 나온다(060).
        -- 임시저장이든 아니든 늘 다시 센다 — 비행편만 고쳐 저장했을 때
        -- 박수가 옛것으로 남으면 숙박비가 조용히 틀린다.
        hotel_nights_before = EXCLUDED.hotel_nights_before,
        hotel_nights_after = EXCLUDED.hotel_nights_after,
        -- 둘 다 이미 "안 보냈으면 저장된 값" 으로 정해져 있다(074·075).
        hotel_before_self = EXCLUDED.hotel_before_self,
        hotel_after_self = EXCLUDED.hotel_after_self,
        -- 픽업은 이 화면 말고 "내 이동 정보" 에서도 끄고 켠다. 안 보낸
        -- 저장이 그 설정을 덮으면 안 된다.
        needs_pickup = CASE WHEN ${needsPickup !== undefined}
          THEN EXCLUDED.needs_pickup ELSE registrations.needs_pickup END,
        pickup_from = CASE WHEN ${pickupFrom !== undefined}
          THEN EXCLUDED.pickup_from ELSE registrations.pickup_from END,
        -- 둘 다 이미 "안 보냈으면 저장된 값" 으로 정해져 있다(081).
        tour_flights = EXCLUDED.tour_flights,
        home_from_tour = EXCLUDED.home_from_tour,
        updated_at = NOW()
      RETURNING id
    `;

    // 수정(재저장)인 경우 프로그램 관리자에게 Telegram 알림 전송 (비동기, 응답 지연 없음)
    if (isUpdate) {
      const name = realName ?? req.user.name ?? '참가자';
      // 완성된 문장 대신 열쇠를 넘긴다(056) — 담당자마다 언어가 다르다.
      const where = country
        ? ` (${country}${branch ? ' / ' + branch : ''})`
        : '';
      const msg = {
        key: 'admRegistrationEdited',
        params: { program: program.name, who: `${name}${where}` },
      };

      notifyProgramAdmins(req.params.programId, msg).catch(err =>
        console.error('관리자 알림 전송 오류:', err.message)
      );
    }

    // 대표자가 이미 동반자로 함께 등록한 사람이면 낼 돈은 0 이다 —
    // 대표자 등록에서 셌다. 위에서 센 금액을 그대로 두면 두 번 낸다.
    if (await coverOf(registration.id)) {
      await sql`UPDATE registrations SET total_cost = 0 WHERE id = ${registration.id}`;
    }

    // 같은 편으로 오는 사람끼리 시각을 맞춘다 — 이 사람이 시각을 적었으면
    // 같은 편의 "시각 미정" 이 채워지고, 모르면 이 사람이 채워진다.
    fillSameFlightLater(req.params.programId);

    res.json({ id: registration.id });
  } catch (err) {
    console.error('등록 저장 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /registrations/:programId/me/submit - 최종 제출
router.post('/:programId/me/submit', requireAuth, async (req, res) => {
  try {
    // 이 등록이 선택한 투어 옵션의 정원·마감 검증 (F6 선착순)
    const [me] = await sql`
      SELECT id, selected_options, real_name, country, cancelled_at,
             hotel_option_key, hotel_nights_before, hotel_nights_after,
             hotel_before_self, hotel_after_self
        FROM registrations
       WHERE program_id = ${req.params.programId} AND user_id = ${req.user.userId}
    `;
    if (!me) return res.status(404).json({ error: '등록 정보가 없습니다' });

    // 이름 없이 제출하면 그 사람은 명단에서 **사라진다**(055). 운영에서
    // 실제로 한 명이 그렇게 되었다 — 나라·지부·나이를 다 적고 제출까지
    // 했는데 이름 칸만 비어서 담당자 화면 어디에도 없었다. 여기서 막는다.
    if (String(me.real_name ?? '').trim() === '') {
      return res.status(400).json({ error: '이름을 적어 주세요' });
    }

    // 수양회 기간 밖에서 자야 하는 밤이 있으면 어느 방을 쓸지 골라야
    // 한다(064). 안 고르고 넘어가면 담당자는 그 사람이 스스로 잡았다는
    // 것인지 아직 안 정했다는 것인지 알 수 없고, 호텔에 몇 방을 잡아야
    // 하는지도 셀 수 없다. 화면에서도 막지만 화면만 믿을 수는 없다.
    //
    // 스스로 해결한다고 한 밤은 셈에서 뺀다(074·075) — 그 밤에는 우리가
    // 잡을 방이 없다. 남은 쪽 박수가 있으면 그만큼은 골라야 한다.
    const nights = chargeableNights({
      before: me.hotel_nights_before,
      after: me.hotel_nights_after,
      beforeSelf: me.hotel_before_self,
      afterSelf: me.hotel_after_self,
    });
    if (nights > 0) {
      const [prog] = await sql`
        SELECT hotel_options FROM programs WHERE id = ${req.params.programId}
      `;
      const levels = Array.isArray(prog?.hotel_options) ? prog.hotel_options : [];
      if (!hotelChoiceOk({ nights, options: levels, key: me.hotel_option_key })) {
        return res.status(400).json({ error: '묵으실 방을 골라 주세요' });
      }
    }

    const selected = me.selected_options ?? [];
    if (selected.length > 0) {
      // 선택한 옵션 중 마감·정원 제약이 있는 것들 조회
      // 정원은 **사람 수**로 센다 — 함께 등록한 동반자는 대표자의 투어에
      // 무조건 같이 가므로(2026-12) 그만큼 자리를 먹는다. 등록 수로 세면 4인 가족이 한 자리로 들어간다.
      // 자기 계정으로도 등록한 동반자 줄은 빼고 센다 — 그 사람은 자기
      // 등록으로 이미 셌다(companion_cover.js).
      const coveredIds = [...(await coveredCompanionIds(req.params.programId))];
      const constrained = await sql`
        SELECT po.id, po.name, po.capacity, po.signup_deadline,
          1 + (SELECT COUNT(*) FROM companions c
                WHERE c.registration_id = ${me.id}
                  AND c.registers_separately = false
                  AND NOT (c.id = ANY(${coveredIds}::uuid[])))::int AS my_heads,
          (SELECT COALESCE(SUM(1 + (
                    SELECT COUNT(*) FROM companions c
                     WHERE c.registration_id = r.id
                       AND c.registers_separately = false
                       AND NOT (c.id = ANY(${coveredIds}::uuid[])))), 0)
             FROM registrations r
           WHERE r.program_id = ${req.params.programId}
             AND r.submitted = true
             AND r.cancelled_at IS NULL
             AND r.id <> ${me.id}
             AND po.id = ANY(r.selected_options)) AS signup_count
        FROM program_options po
        WHERE po.program_id = ${req.params.programId}
          AND po.id = ANY(${selected})
          AND (po.capacity IS NOT NULL OR po.signup_deadline IS NOT NULL)
      `;
      for (const o of constrained) {
        if (o.signup_deadline && new Date(o.signup_deadline) < new Date()) {
          return res.status(422).json({
            code: 'TOUR_CLOSED', optionId: o.id, optionName: o.name,
            error: `"${o.name}" 투어는 신청이 마감되었습니다`,
          });
        }
        if (o.capacity != null && Number(o.signup_count) + Number(o.my_heads) > o.capacity) {
          return res.status(422).json({
            code: 'TOUR_FULL', optionId: o.id, optionName: o.name,
            error: `"${o.name}" 투어는 정원이 마감되었습니다`,
          });
        }
      }
    }

    const result = await sql`
      UPDATE registrations
      -- 취소했던 사람이 다시 제출하면 그것이 곧 "다시 간다" 는 뜻이다(076).
      SET submitted = true, updated_at = NOW(),
          cancelled_at = NULL, cancelled_by = NULL, cancel_reason = NULL,
          cancel_reason_code = NULL
      WHERE program_id = ${req.params.programId}
        AND user_id = ${req.user.userId}
      RETURNING id, real_name
    `;

    if (result.length === 0) {
      return res.status(404).json({ error: '등록 정보가 없습니다' });
    }

    // 취소했던 사람이 다시 온다 — 기록에 남긴다(082).
    if (me.cancelled_at) {
      await sql.transaction((client) =>
        logCancelEvent(client, {
          registrationId: me.id,
          action: 'resubmit',
          byUserId: req.user.userId,
        }),
      );
    }

    // 최종 제출 시에도 관리자 알림
    const [program] = await sql`SELECT name FROM programs WHERE id = ${req.params.programId}`;
    const name = result[0].real_name ?? req.user.name ?? '참가자';
    const msg = {
      key: 'admRegistrationSubmitted',
      params: { program: program?.name ?? '', who: name },
    };

    notifyProgramAdmins(req.params.programId, msg).catch(err =>
      console.error('제출 알림 전송 오류:', err.message)
    );

    res.json({ success: true });
  } catch (err) {
    console.error('제출 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /registrations/:programId/me/cancel - 본인이 참석을 취소한다(076)
//
// 못 가게 된 사람이 담당자에게 따로 연락하지 않아도 되게 한다. 연락이
// 안 닿으면 그 사람 몫의 침대와 좌석이 끝까지 잡혀 있다.
//
// 행은 남는다 — 다시 제출하면 적어 둔 그대로 되살아난다. 이미 낸 돈은
// 자동으로 돌려주지 않는다. 환불은 담당자가 판단한다.
router.post('/:programId/me/cancel', requireAuth, async (req, res) => {
  try {
    const [me] = await sql`
      SELECT id, cancelled_at FROM registrations
       WHERE program_id = ${req.params.programId} AND user_id = ${req.user.userId}
    `;
    if (!me) return res.status(404).json({ error: '등록 정보가 없습니다' });
    if (me.cancelled_at) return res.json({ success: true, alreadyCancelled: true });

    const reason = normalizeCancelReason(req.body?.reason);
    const row = await cancelRegistration({
      registrationId: me.id,
      byUserId: req.user.userId,
      reason,
      reasonCode: normalizeCancelReasonCode(req.body?.reasonCode),
    });

    if (row) {
      const [program] = await sql`SELECT name FROM programs WHERE id = ${req.params.programId}`;
      const who = row.real_name || req.user.name || '';
      notifyProgramAdmins(req.params.programId, {
        key: 'admRegistrationCancelled',
        params: {
          program: program?.name ?? '',
          who,
          // 텔레그램은 HTML 로 받는다. 이유에 < 가 섞이면 메시지 전체가 거절된다.
          reason: reason
            ? `\n💬 ${reason.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')}`
            : '',
        },
      }).catch((err) => console.error('취소 알림 전송 오류:', err.message));
    }

    res.json({ success: true });
  } catch (err) {
    console.error('참석 취소 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// PUT /registrations/:programId/departure-check - 출발 여부 자가 확인 답변
//
// 운항 API 대신 본인에게 묻는다(026). 공항에 있는 사람보다 정확한 소식통은 없다.
// 이 답은 배차와 직결되므로 관리자 명부에 그대로 보인다.
const CHECK_STATUS = ['on_time', 'delayed', 'cancelled'];

router.put('/:programId/departure-check', requireAuth, async (req, res) => {
  const { status, newTime, note, leg } = req.body;

  if (!CHECK_STATUS.includes(status)) {
    return res.status(400).json({ error: '출발 상태가 올바르지 않습니다' });
  }
  // 지연이라면 언제로 밀렸는지가 핵심이다. 그것 없이 "지연"만 받으면
  // 픽업 담당자는 아무것도 다시 짤 수 없다.
  if (status === 'delayed' && !newTime) {
    return res.status(400).json({ error: '지연된 출발 시각을 함께 적어 주십시오' });
  }

  try {
    const payload = {
      leg: leg === 'arrival' ? 'arrival' : 'departure',
      status,
      new_time: status === 'delayed' ? String(newTime) : null,
      note: typeof note === 'string' && note.trim() ? note.trim() : null,
      answered_at: new Date().toISOString(),
    };

    const rows = await sql`
      UPDATE registrations
         SET departure_check = ${JSON.stringify(payload)}::jsonb,
             updated_at = NOW()
       WHERE program_id = ${req.params.programId} AND user_id = ${req.user.userId}
      RETURNING id, real_name
    `;
    if (!rows.length) return res.status(404).json({ error: '등록을 찾을 수 없습니다' });

    // 정상 출발은 알리지 않는다 — 수백 명이 "정상"이라고 답할 때마다 울리면
    // 담당자는 곧 알림을 꺼 버리고, 정작 결항 소식을 놓친다.
    if (status !== 'on_time') {
      // 문장 안에 또 문장이 들어간다(지연이냐 결항이냐). 열쇠를 값으로
      // 넘기면 say 가 같은 언어로 마저 짓는다(056).
      //
      // 참가자가 덧붙인 말(note)은 그 사람의 말이라 옮기지 않는다.
      notifyProgramAdmins(req.params.programId, {
        key: 'admDepartureChanged',
        params: {
          who: rows[0].real_name,
          what: status === 'delayed'
            ? { key: 'admDepartureDelayed', params: { when: payload.new_time } }
            : { key: 'admDepartureCancelled' },
          note: payload.note ? `\n📝 ${payload.note}` : '',
        },
      }).catch((err) => console.error('출발 변경 알림 오류:', err.message));
    }

    res.json({ departureCheck: payload });
  } catch (err) {
    console.error('출발 확인 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

export default router;
