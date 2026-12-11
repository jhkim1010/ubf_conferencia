import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mana/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/flight_moment.dart';
import '../../transport/providers/transport_provider.dart';
import '../providers/retreat_provider.dart';

const _brand = Color(0xFF2F4A7A);
const _brandDeep = Color(0xFF1E3257);
const _brandSoft = Color(0xFFEAF0FA);
const _muted = Color(0xFF5A6275);
const _line = Color(0xFFE3E6EE);
const _amber = Color(0xFFB35C00);

/// 도착하는 날 · 떠나는 날 카드(2026-12).
///
/// 오늘이 내 도착편 또는 출발편 날짜일 때만 보인다. 그날 필요한 것은 비행과
/// 차뿐이다 — 어느 편으로 언제 닿는지, 차가 몇 시에 어디서 떠나는지, 운전하는
/// 분께 어떻게 연락하는지.
class TravelDayCard extends ConsumerWidget {
  const TravelDayCard({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myAssignmentProvider(programId)).valueOrNull;
    if (mine == null) return const SizedBox.shrink();
    final now = DateTime.now();
    bool isToday(DateTime? d) =>
        d != null &&
        d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;

    final arrival = (mine['arrival_flight'] as Map?) ?? const {};
    final departure = (mine['departure_flight'] as Map?) ?? const {};
    final arr = FlightMoment.parse(arrival['scheduled_arrival']);
    final dep = FlightMoment.parse(departure['scheduled_departure']);
    final arriving = isToday(arr.date);
    final leaving = isToday(dep.date);
    if (!arriving && !leaving) return const SizedBox.shrink();

    final transport = ref.watch(myTransportProvider(programId)).valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (arriving)
          _Card(
            programId: programId,
            arriving: true,
            flight: Map<String, dynamic>.from(arrival),
            moment: arr,
            run: transport?['arrival'] as Map?,
            transport: transport,
          ),
        if (leaving)
          _Card(
            programId: programId,
            arriving: false,
            flight: Map<String, dynamic>.from(departure),
            moment: dep,
            run: transport?['departure'] as Map?,
            transport: transport,
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.programId,
    required this.arriving,
    required this.flight,
    required this.moment,
    required this.run,
    required this.transport,
  });

  final String programId;
  final bool arriving;
  final Map<String, dynamic> flight;
  final FlightMoment moment;
  final Map? run;
  final Map<String, dynamic>? transport;

  String _hm(BuildContext context, TimeOfDay t) => MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(t, alwaysUse24HourFormat: true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final flightNo = '${flight['flight_no'] ?? ''}'.trim();
    final airport =
        '${flight[arriving ? 'arrival_airport' : 'departure_airport'] ?? ''}'
            .trim();
    final t = moment.time;
    final when = t == null
        ? l10n.rtTimeUnknown
        : (arriving
              ? l10n.rtLands(_hm(context, t))
              : l10n.rtTakesOff(_hm(context, t)));

    // 차. 배정이 없으면 "아직"을 알리되, 차가 필요 없는 사람(현지·직접 이동)
    // 에게는 아무 말도 하지 않는다.
    final r = run;
    final needsRide =
        transport != null &&
        transport!['needsPickup'] != false &&
        transport!['pickupExempt'] != true;
    final departAt = DateTime.tryParse('${r?['depart_at'] ?? ''}')?.toLocal();
    final phone = '${r?['driver_phone'] ?? ''}'.trim();
    final coPax = ((r?['co_passengers'] as List?) ?? const []).length;

    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: _muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                arriving ? Icons.flight_land : Icons.flight_takeoff,
                color: _brand,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                arriving ? l10n.rtArrivalDay : l10n.rtDepartureDay,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _brand,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            [flightNo, airport].where((s) => s.isNotEmpty).join(' · '),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          Text(
            when,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: t == null ? _amber : _brandDeep,
            ),
          ),
          if (arriving && t == null) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _amber,
                side: const BorderSide(color: _amber),
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: () => context.push('/registration/$programId'),
              child: Text(l10n.rtArrivalFix),
            ),
          ],
          if (r != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _brandSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (departAt != null)
                    Text(
                      l10n.rtRideLeaves(
                        _hm(context, TimeOfDay.fromDateTime(departAt)),
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _brandDeep,
                      ),
                    ),
                  if ('${r['meet_point'] ?? ''}'.trim().isNotEmpty)
                    line(l10n.rtMeetPoint, '${r['meet_point']}'),
                  if ('${r['vehicle'] ?? ''}'.trim().isNotEmpty)
                    line(l10n.rtVehicle, '${r['vehicle']}'),
                  if ('${r['driver_name'] ?? ''}'.trim().isNotEmpty)
                    line(l10n.rtDriver, '${r['driver_name']}'),
                  if (coPax > 0) line('', l10n.rtRidingWith(coPax)),
                ],
              ),
            ),
            if (phone.isNotEmpty) ...[
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _brand,
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
                icon: const Icon(Icons.call, size: 18),
                label: Text(l10n.rtCallDriver),
              ),
            ],
          ] else if (needsRide) ...[
            const SizedBox(height: 10),
            Text(
              l10n.rtNoRideYet,
              style: const TextStyle(fontSize: 13, color: _muted, height: 1.45),
            ),
          ],
        ],
      ),
    );
  }
}
