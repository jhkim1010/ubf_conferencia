import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/i18n_text.dart';
import '../../../core/utils/registration_cost.dart';
import '../../../core/utils/venue_link.dart';
import '../../../core/utils/tour_extras.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../program/providers/program_provider.dart';
import '../providers/registration_provider.dart';
import '../widgets/cancel_sheet.dart';
import '../widgets/tour_legs.dart';
import 'package:mana/l10n/app_localizations.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/api_client.dart';
import '../../../core/constants/world_countries.dart';

// 등록 요약 화면 - 모든 정보 확인 + 총 비용 표시
// 날짜만 보여준다. 서버가 주는 값은 '2027-02-10T03:00:00.000Z' 같은 타임스탬프라
// 그대로 붙이면 시각과 UTC 표시까지 화면에 나온다. 실제로 그렇게 나오고 있었다.
//
// 문자열 앞부분을 자르기만 한다. DateTime 으로 파싱하면 UTC → 로컬 변환이 일어나
// 시차에 따라 날짜가 하루 밀린다 (수양회 시작일이 하루 당겨져 보이게 된다).
String _ymd(Object? raw) {
  if (raw == null) return '';
  final s = raw.toString();
  return s.length >= 10 ? s.substring(0, 10) : s;
}

// 항공편 카드의 줄들.
//
// 예매 전이면 항공편 번호·공항 줄을 빼고 날짜에 "(예상 — 미예매)" 를 붙인다.
// 빈 칸으로 남겨 두면 "아직 안 적은 사람"과 "아직 안 산 사람"이 구별되지
// 않는다 — 담당자가 배차를 짤 때 이 둘을 다르게 다뤄야 한다.
List<Widget> _flightRows(
  AppLocalizations l10n,
  Map<String, dynamic> flight, {
  required String airportLabel,
  required String airportKey,
  required String whenLabel,
  required String whenKey,
}) {
  final when = _flightWhen(flight[whenKey]);
  if (flight['estimated'] == true) {
    return [
      _InfoRow(
        whenLabel,
        when.isEmpty
            ? l10n.expFlightEstimated
            : '$when ${l10n.expFlightEstimated}',
      ),
    ];
  }

  String orDash(Object? v) {
    final s = v?.toString().trim() ?? '';
    return s.isEmpty ? '-' : s;
  }

  return [
    _InfoRow(l10n.summaryFlightNo, orDash(flight['flight_no'])),
    _InfoRow(airportLabel, orDash(flight[airportKey])),
    _InfoRow(whenLabel, when.isEmpty ? '-' : when),
  ];
}

// 항공편 시각. 날짜 + (있으면) 시:분.
//
// 여기도 자르기만 한다 — _ymd 와 같은 이유다. 자정(00:00)은 시각을 붙이지
// 않는다. 예매 전 예상 날짜는 시각 없이 자정으로 저장되므로, 그대로 붙이면
// "새벽 0시 도착"이라는 없는 정보를 만들어 낸다.
String _flightWhen(Object? raw) {
  final s = raw?.toString() ?? '';
  if (s.length < 10) return s;
  final date = s.substring(0, 10);
  if (s.length < 16 || s[10] != 'T') return date;
  final time = s.substring(11, 16);
  return time == '00:00' ? date : '$date $time';
}

String _period(Object? start, Object? end) {
  final a = _ymd(start);
  final b = _ymd(end);
  if (b.isEmpty || b == a) return a;
  return '$a ~ $b';
}

class SummaryScreen extends ConsumerWidget {
  final String programId;

  const SummaryScreen({super.key, required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(registrationFormProvider(programId));
    final programAsync = ref.watch(programByIdProvider(programId));
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.summaryTitle)),
      body: programAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.commonErrorDetail('$e'))),
        data: (program) {
          if (program == null) return const SizedBox.shrink();

          final options = List<Map<String, dynamic>>.from(
            program['program_options'] as List? ?? [],
          );

          // 선택된 옵션 목록 및 비용 계산
          final currency = Currency.of(program['currency'] as String?);

          // 수양회 전후 숙박(028). 등급을 고른 사람에게만 보여준다.
          // 예상 금액은 여기서 계산한다 — 저장해 두면 단가를 고친 뒤에도
          // 옛 금액이 남아 참가자와 담당자가 다른 숫자를 본다.
          final hotelOptions = List<Map<String, dynamic>>.from(
            program['hotel_options'] as List? ?? const [],
          );
          final hotelPicked = hotelOptions
              .cast<Map<String, dynamic>?>()
              .firstWhere(
                (o) => o?['key'] == formState.hotelOptionKey,
                orElse: () => null,
              );
          // 셈은 한 곳에서 한다(064). 등록 내내 따라다니는 비용 막대와 이
          // 화면이 다른 숫자를 보여주면 참가자는 어느 쪽을 믿을지 알 수 없다.
          final saved = ref.watch(registrationProvider(programId)).valueOrNull;
          final cancelled = saved?['cancelled_at'] != null;
          final cost = RegistrationCost.of(
            program: program,
            // 어린이 참가비(073). 비용 막대와 같은 목록을 본다.
            companions:
                ref.watch(myCompanionsProvider(programId)).valueOrNull ??
                const [],
            feeTier: formState.feeTier,
            selectedOptionIds: formState.selectedOptions,
            hotelOptionKey: formState.hotelOptionKey,
            hotelNightsBefore: formState.hotelNightsBefore,
            hotelNightsAfter: formState.hotelNightsAfter,
            hotelBeforeSelf: formState.hotelBeforeSelf,
            hotelAfterSelf: formState.hotelAfterSelf,
            savedDiscountStatus: saved?['discount_status'] as String?,
            savedDiscountAmount: saved?['discount_amount'],
            // 돌아가는 비행기를 안 적었으면 전후 숙박비를 아직 셀 수 없다(066).
            lodgingNeedsFlight: RegistrationCost.lodgingPendingFlight(
              hostCountry: program['host_country'] as String?,
              country: formState.country,
              departureFlight: formState.departureFlight,
            ),
          );
          final hotelEstimate = cost.hotelEstimate;
          // 스스로 해결한다고 한 밤이 실제로 있는가(074·075).
          final selfBefore =
              formState.hotelBeforeSelf && formState.hotelNightsBefore > 0;
          final selfAfter =
              formState.hotelAfterSelf && formState.hotelNightsAfter > 0;

          final selectedOptionDetails = options
              .where(
                (o) => formState.selectedOptions.contains(o['id'] as String),
              )
              .toList();

          final tierFee = switch (formState.feeTier) {
            'basic' => Money.parse(program['fee_basic']),
            'premium' => Money.parse(program['fee_premium']),
            _ => null,
          };
          // 승인된 할인만이다. 신청 중인 금액을 미리 빼면 아직 결정되지도
          // 않은 감액을 확정된 것처럼 보여주게 된다.
          final approvedDiscount = cost.discount;
          // 대표자가 이 사람을 동반자로 함께 등록했으면 돈은 대표자가 낸다 —
          // 서버가 이 등록의 낼 돈을 0 으로 둔다(companion_cover.js).
          final coveredBy = '${saved?['covered_by'] ?? ''}'.trim();
          final totalCost = coveredBy.isNotEmpty ? 0.0 : cost.due;

          // 따로 나갈 돈(061). **투어 값에 안 들어 있는 것만이다** — 수양회
          // 전후 숙박비는 064 부터 우리가 받으므로 위의 합계 안에 있다.
          //
          // **어느 투어의 무엇인지 한 줄씩 적는다.** 예전에는 "이 밖에 따로
          // 내실 돈이 약 30 더 있습니다" 라고만 했는데, 그 30 이 City Tour 의
          // 숙박비인데도 수양회 호텔로 읽혔다 — 호텔을 방금 거절한 사람이
          // "필요 없다고 했는데 왜 나오느냐" 고 물어 왔다.
          //
          // 금액을 모르는 것이 섞이면 그 사실을 함께 말한다 — 아는 것만
          // 더해 놓으면 그것이 전부인 줄 알고 돈을 덜 챙겨 온다.
          final extras = TourExtras.of(selectedOptionDetails);
          final extrasLine = switch (extrasLineOf(
            known: cost.extrasKnown,
            unsure: cost.extrasUnsure,
          )) {
            ExtrasLine.none => null,
            ExtrasLine.known => l10n.summaryPlusEstimated(
              currency.format(cost.extrasKnown),
            ),
            ExtrasLine.knownAndUnsure => l10n.summaryPlusEstimatedSome(
              currency.format(cost.extrasKnown),
            ),
            ExtrasLine.unsureOnly => l10n.summaryPlusUnknownOnly,
          };

          String whatOf(ExtraItem it) => switch (it.kind) {
            ExtraKind.meals => l10n.costBarExtraKindMeals,
            ExtraKind.lodging => l10n.costBarExtraKindLodging,
            ExtraKind.airfare => l10n.costBarExtraKindAirfare,
            // 담당자가 이름 붙여 더한 항목(062)은 그 이름을 그대로 쓴다.
            null => it.label ?? l10n.costBarExtraKindOther,
          };

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // 참석을 취소한 사람(076). 제출 버튼이 곧 "다시 간다" 이므로
              // 그 사실만 알리면 된다.
              if (cancelled)
                Card(
                  color: Colors.orange.shade50,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(
                      Icons.event_busy,
                      color: Colors.deepOrange,
                    ),
                    title: Text(l10n.cancelledBanner),
                  ),
                ),
              // 프로그램 정보
              _SectionCard(
                title: l10n.summarySectionProgram,
                icon: Icons.event,
                children: [
                  _InfoRow(l10n.summaryName, program['name'] ?? ''),
                  _InfoRow(
                    l10n.summaryLocation,
                    program['location'] ?? '',
                    // 장소 홈페이지(065). 1번 화면과 같은 자리에서 열린다.
                    link: VenueLink.parse(program['venue_url']),
                  ),
                  if (program['start_date'] != null)
                    _InfoRow(
                      l10n.summaryPeriod,
                      _period(program['start_date'], program['end_date']),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // 개인 정보
              _SectionCard(
                title: l10n.regStepPersonal,
                icon: Icons.person,
                onEdit: () => context.go('/registration/$programId'),
                children: [
                  _InfoRow(
                    l10n.summaryCountry,
                    WorldCountries.display(formState.country) ?? '-',
                  ),
                  _InfoRow(l10n.summaryBranch, formState.branch ?? '-'),
                  _InfoRow(l10n.summaryRealName, formState.realName ?? '-'),
                  _InfoRow(l10n.summaryBibleName, formState.bibleName ?? '-'),
                  // 적으신 분에게만 보여준다(068). 선택이라 빈 줄이 남으면
                  // 안 적은 것이 빠뜨린 것처럼 보인다.
                  if ((formState.phone ?? '').trim().isNotEmpty)
                    _InfoRow(l10n.regPhone, formState.phone!.trim()),
                  _InfoRow(
                    l10n.regGender,
                    formState.gender == 'M'
                        ? l10n.genderMale
                        : formState.gender == 'F'
                        ? l10n.genderFemale
                        : '-',
                  ),
                  _InfoRow(l10n.summaryAge, formState.age?.toString() ?? '-'),
                ],
              ),
              const SizedBox(height: 12),

              // 도착 비행기
              if (formState.arrivalFlight != null)
                _SectionCard(
                  title: l10n.regStepArrival,
                  icon: Icons.flight_land,
                  onEdit: () => context.go('/registration/$programId'),
                  children: _flightRows(
                    l10n,
                    formState.arrivalFlight!,
                    airportLabel: l10n.summaryArrAirport,
                    airportKey: 'arrival_airport',
                    whenLabel: l10n.summaryArrTime,
                    whenKey: 'scheduled_arrival',
                  ),
                ),
              if (formState.arrivalFlight != null) const SizedBox(height: 12),

              // 투어 때 타는 비행기(081). 여정 순서대로 — 오는 편과 집에 가는 편 사이.
              if (formState.tourFlights.isNotEmpty) ...[
                _SectionCard(
                  title: l10n.regStepTourFlights,
                  icon: Icons.connecting_airports,
                  onEdit: () => context.go('/registration/$programId'),
                  children: [
                    for (final leg in formState.tourFlights) ...[
                      TourLegCard(
                        leg: leg,
                        tourName: options
                            .where((o) => o['id'] == leg['tour_id'])
                            .map(
                              (o) => tourNameOf(
                                o,
                                Localizations.localeOf(context).languageCode,
                              ),
                            )
                            .firstOrNull,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // 출발 비행기
              if (formState.departureFlight != null)
                _SectionCard(
                  title: l10n.regStepDeparture,
                  icon: Icons.flight_takeoff,
                  onEdit: () => context.go('/registration/$programId'),
                  children: _flightRows(
                    l10n,
                    formState.departureFlight!,
                    airportLabel: l10n.summaryDepAirport,
                    airportKey: 'departure_airport',
                    whenLabel: l10n.summaryDepTime,
                    whenKey: 'scheduled_departure',
                  ),
                ),
              if (formState.departureFlight != null) const SizedBox(height: 12),

              // 음식 특별 사항
              if (formState.foodRequirements?.isNotEmpty == true)
                _SectionCard(
                  title: l10n.summarySectionFood,
                  icon: Icons.restaurant,
                  onEdit: () => context.go('/registration/$programId'),
                  children: [_InfoRow('', formState.foodRequirements ?? '-')],
                ),
              if (formState.foodRequirements?.isNotEmpty == true)
                const SizedBox(height: 12),

              // 선택 옵션
              if (selectedOptionDetails.isNotEmpty)
                _SectionCard(
                  title: l10n.summarySectionOptions,
                  icon: Icons.checklist,
                  onEdit: () => context.go('/registration/$programId'),
                  children: selectedOptionDetails
                      .map(
                        (o) => _InfoRow(
                          pickI18n(
                                o['nameI18n'],
                                Localizations.localeOf(context).languageCode,
                                o['name'],
                              ) ??
                              '',
                          currency.format(Money.parse(o['cost'])),
                        ),
                      )
                      .toList(),
                ),
              if (selectedOptionDetails.isNotEmpty) const SizedBox(height: 12),

              // 룸메이트
              if (formState.roommatePreference?.isNotEmpty == true)
                _SectionCard(
                  title: l10n.summarySectionRoommate,
                  icon: Icons.hotel,
                  onEdit: () => context.go('/registration/$programId'),
                  children: [_InfoRow('', formState.roommatePreference ?? '-')],
                ),

              // 수양회 전후 숙박(028). 고른 사람에게만 보인다.
              //
              // 참가비 총액과 **분리해서** 보여준다. 아래 총액에 섞어 놓으면
              // 그 금액을 입금해야 하는 줄 알고, 호텔 값을 두 번 내거나
              // 아예 안 내게 된다.
              //
              // 숙소를 스스로 해결하는 사람(074·075)에게도 보인다. 등급을 안
              // 골랐어도 "N박은 직접 해결 · 숙박비 없음" 을 확인시켜야 한다 —
              // 안 보이면 그 선택이 저장됐는지 알 수 없다.
              if (hotelPicked != null || selfBefore || selfAfter) ...[
                const SizedBox(height: 12),
                _SectionCard(
                  title: l10n.summarySectionHotel,
                  icon: Icons.hotel_outlined,
                  onEdit: () => context.go('/registration/$programId'),
                  children: [
                    if (hotelPicked != null)
                      _InfoRow(
                        optionLabelFor(
                          hotelPicked,
                          Localizations.localeOf(context).languageCode,
                        ),
                        hotelEstimate != null
                            ? currency.format(hotelEstimate)
                            : l10n.hotelPriceTbd,
                      ),
                    _InfoRow(
                      '',
                      l10n.summaryHotelNights(
                        formState.hotelNightsBefore,
                        formState.hotelNightsAfter,
                      ),
                    ),
                    if (selfBefore)
                      _InfoRow(
                        '',
                        l10n.hotelBeforeSelfSummary(
                          formState.hotelNightsBefore,
                        ),
                      ),
                    if (selfAfter)
                      _InfoRow(
                        '',
                        l10n.hotelAfterSelfSummary(formState.hotelNightsAfter),
                      ),
                    if (hotelPicked != null) _InfoRow('', l10n.hotelNotInFee),
                  ],
                ),
              ],

              // 참가비 등급 + 할인
              if (tierFee != null || formState.discountRequested) ...[
                const SizedBox(height: 12),
                _SectionCard(
                  title: l10n.regStepFee,
                  icon: Icons.payments_outlined,
                  onEdit: () => context.go('/registration/$programId'),
                  children: [
                    if (tierFee != null)
                      _InfoRow(
                        formState.feeTier == 'premium'
                            ? l10n.feeTierPremium
                            : l10n.feeTierBasic,
                        currency.format(tierFee),
                      ),
                    // 어린이 참가비(073). 합계에만 넣고 줄을 안 두면 항목을
                    // 더한 값과 합계가 어긋나 "왜 이 금액인가" 를 묻게 된다.
                    if (cost.childFee > 0)
                      _InfoRow(
                        l10n.summaryChildFee(cost.childCount),
                        currency.format(cost.childFee),
                      ),
                    if (formState.discountRequested)
                      _InfoRow(
                        l10n.discountTitle,
                        // 승인 전에는 금액이 아니라 상태를 보여준다.
                        approvedDiscount > 0
                            ? '- ${currency.format(approvedDiscount)}'
                            : saved?['discount_status'] == 'rejected'
                            ? l10n.discountStatusRejected
                            : l10n.discountStatusPending,
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 20),

              // 총 비용
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.summaryTotalCost,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cost.dueIsRange && coveredBy.isEmpty
                          ? l10n.costBarRange(
                              currency.format(cost.due),
                              currency.format(cost.dueMax),
                            )
                          : currency.format(totalCost),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    if (coveredBy.isNotEmpty)
                      Text(
                        l10n.summaryCoveredBy(coveredBy),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      )
                    else if (totalCost == 0)
                      Text(
                        l10n.summaryNoPaidOptions,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    // 숙박 등급을 아직 안 골랐으면 그 말을 한다(064).
                    // 숙박비는 이제 합계 안에 들어가므로, 안 고른 채로 두면
                    // 합계가 실제보다 적다. 말해 주지 않으면 나중에 늘어난
                    // 금액을 보고 놀란다.
                    if (cost.lodgingNeedsFlight)
                      Text(
                        l10n.costBarLodgingNeedsFlight,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[700],
                        ),
                      )
                    else if (cost.dueUnsure)
                      Text(
                        l10n.costBarLodgingPending,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                    // 참가비 옆에 **따로 나갈 돈**을 함께 말해 준다(061).
                    // 투어 값에 안 들어 있는 밥값·항공권이다. 합계에
                    // 더하지는 않는다 — 우리에게 내는 돈이 아니고 예상일
                    // 뿐이라, 더하면 확정된 청구서처럼 보인다.
                    if (extrasLine != null) ...[
                      const Divider(height: 20),
                      Text(
                        l10n.summaryExtrasTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 6),
                      // 어느 투어의 무엇인지 한 줄씩.
                      for (final it in extras.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.summaryExtrasItem(
                                    it.tour ?? '',
                                    whatOf(it),
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Text(
                                it.amount == null
                                    ? l10n.epTourEstimateUnknown
                                    : currency.format(it.amount),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        extrasLine,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.summaryExtrasHelp,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 입국 카드 버튼 (공항/연락처 정보가 있을 때만 표시)
              if (program['nearest_airport'] != null ||
                  program['contact1_name'] != null ||
                  program['contact2_name'] != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.flight_land),
                  label: Text(l10n.summaryViewImmigration),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1A3A6B),
                    side: const BorderSide(color: Color(0xFF1A3A6B)),
                  ),
                  onPressed: () =>
                      context.push('/program/$programId/immigration'),
                ),

              // 내 이동(배차) 버튼 — 국제 수양회에서 항공편 있을 때
              if (program['program_type'] != 'local')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.directions_bus),
                    label: Text(l10n.mtrTitle),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F7A6E),
                      side: const BorderSide(color: Color(0xFF0F7A6E)),
                    ),
                    onPressed: () =>
                        context.push('/program/$programId/my-transport'),
                  ),
                ),

              const SizedBox(height: 24),

              // 제출 버튼
              ElevatedButton(
                onPressed: () => _submit(context, ref, options),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.summarySubmit),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/registration/$programId'),
                child: Text(l10n.summaryEditBtn),
              ),
              // 못 가게 된 사람이 담당자를 찾지 않아도 되게 한다(076).
              // 서버에 등록이 있을 때만 — 없으면 취소할 것도 없다.
              if (saved != null && !cancelled) ...[
                const SizedBox(height: 28),
                TextButton.icon(
                  icon: const Icon(Icons.event_busy),
                  label: Text(l10n.cancelAttend),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: () => _cancel(
                    context,
                    ref,
                    heads:
                        1 +
                        (ref
                                    .watch(myCompanionsProvider(programId))
                                    .valueOrNull ??
                                const [])
                            .where((c) => c['registers_separately'] == false)
                            .length,
                    paid: _paidOf(saved),
                    currency: currency,
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  /// 낸 돈 — 확인됐거나 확인 중인 것.
  static num? _paidOf(Map<String, dynamic>? saved) {
    final pay = (saved?['payment'] as Map?) ?? const {};
    if (pay['status'] != 'confirmed' && pay['status'] != 'pending') return null;
    final v = Money.parse(pay['amount']) ?? 0;
    return v > 0 ? v : null;
  }

  /// 참석 취소(076·082). 첫 화면 카드와 같은 확인 창을 쓴다.
  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref, {
    required int heads,
    required num? paid,
    required Currency currency,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showCancelSheet(
      context,
      heads: heads,
      paidText: paid == null ? null : currency.format(paid),
      onEditInstead: () => context.go('/registration/$programId'),
    );
    if (choice == null || !context.mounted) return;

    try {
      await ApiClient.cancelMyRegistration(
        programId,
        reason: choice.note,
        reasonCode: choice.code,
      );
      ref.invalidate(registrationProvider(programId));
      ref.invalidate(myRegistrationsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.cancelAttendDone)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> options,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    // 제출 확인 다이얼로그
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.summarySubmit),
        content: Text(l10n.summarySubmitConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.summarySubmit),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    // 로딩 표시
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await ref
          .read(registrationFormProvider(programId).notifier)
          .submit(options);
      // 취소했던 사람이면 제출로 취소가 풀렸다(076). 안내 띠를 걷는다.
      ref.invalidate(registrationProvider(programId));
      ref.invalidate(myRegistrationsProvider);

      if (!context.mounted) return;
      Navigator.pop(context); // 로딩 닫기

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(l10n.summarySubmitDone),
          content: Text(l10n.summarySubmitDoneMsg),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.actionConfirm),
            ),
          ],
        ),
      );

      if (context.mounted) context.go('/home');
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // 로딩 닫기
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.summarySubmitFailed('$e')),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }
}

// ─── 섹션 카드 위젯 ─────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final VoidCallback? onEdit;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const Spacer(),
                if (onEdit != null)
                  TextButton(
                    onPressed: onEdit,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(AppLocalizations.of(context)!.actionEdit),
                  ),
              ],
            ),
            const Divider(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  /// 있으면 이 줄이 눌린다(065). 못 여는 주소면 null 이라 그냥 글자로 남는다.
  final VenueLink? link;

  const _InfoRow(this.label, this.value, {this.link});

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) ...[
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text.rich(
              TextSpan(
                text: value,
                children: link == null ? null : const [TextSpan(text: '  ↗')],
              ),
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: link == null
                    ? null
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );

    if (link == null) return row;
    return InkWell(
      onTap: () => launchUrl(link!.uri, mode: LaunchMode.externalApplication),
      child: row,
    );
  }
}
