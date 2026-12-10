import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/flight_api_service.dart';
import '../../../../core/utils/flight_date_window.dart';
import '../../../../core/utils/flight_moment.dart';
import '../../../program/providers/program_provider.dart';
import '../../providers/registration_provider.dart';
import 'package:mana/l10n/app_localizations.dart';

// 도착/출발 비행기 정보 입력 + AviationStack API 연동
class FlightInfoStep extends ConsumerStatefulWidget {
  final String programId;
  final bool isArrival;
  final bool enabled;
  // 참가자 거주 국가 == 개최 국가면 항공편 입력을 기본 생략 (필요 시 추가)
  final bool sameCountryAsHost;

  const FlightInfoStep({
    super.key,
    required this.programId,
    required this.isArrival,
    this.enabled = true,
    this.sameCountryAsHost = false,
  });

  @override
  ConsumerState<FlightInfoStep> createState() => _FlightInfoStepState();
}

class _FlightInfoStepState extends ConsumerState<FlightInfoStep> {
  late final TextEditingController _dateLabelController; // 날짜 표시용
  late final TextEditingController _flightNoController;
  late final TextEditingController _airportController;
  late final TextEditingController _noteController;
  late final TextEditingController _timeLabelController; // 시각 표시용

  DateTime? _selectedDate;

  /// 예정 시각(공항 현지). 모르면 null — 자정으로 저장된다.
  TimeOfDay? _selectedTime;

  /// 날짜나 시각을 이 화면에서 바꿨는가. 안 바꿨으면 저장된 문자열을
  /// 그대로 돌려보낸다 — 다시 만들면 'Z' 같은 표기가 달라진다.
  bool _whenTouched = false;

  /// 처음 열었을 때의 값. 이 화면에 칸이 없는 값(반대쪽 시각 등)을 지키는 데 쓴다.
  Map<String, dynamic>? _original;
  bool _isSearching = false;
  String? _searchError;
  FlightInfo? _flightInfo;
  bool _addFlightAnyway = false; // 동일 국가라도 항공편을 직접 추가한 경우

  // 아직 항공권을 사지 않은 경우. 날짜만 남기고 항공편 항목은 감춘다.
  //
  // 이 값이 참이면 준비 현황에서 "항공편 확정"으로 세지 않는다 — 예상 날짜가
  // 확정 항공편처럼 집계되면 담당자는 다 모였다고 믿게 된다.
  bool _estimated = false;

  @override
  void initState() {
    super.initState();
    final state = ref.read(registrationFormProvider(widget.programId));
    final data = widget.isArrival ? state.arrivalFlight : state.departureFlight;

    _original = data == null ? null : Map<String, dynamic>.from(data);

    // 저장된 날짜·시각 복원. 자정은 "시각 모름" 이다(flight_moment.dart).
    final saved = FlightMoment.parse(data?[_whenKey]);
    _selectedDate = saved.date;
    _selectedTime = saved.time;

    _estimated = data?['estimated'] == true;

    _dateLabelController = TextEditingController(
      text: _formatDate(_selectedDate),
    );
    _flightNoController = TextEditingController(text: data?['flight_no'] ?? '');
    _airportController = TextEditingController(
      text: widget.isArrival
          ? (data?['arrival_airport'] ?? '')
          : (data?['departure_airport'] ?? ''),
    );
    // 도착·출발 공항이 다를 수 있고, 거기서 어떻게 오는지는 담당자가
    // 알아야 배차를 짤 수 있다. 칸이 없어서 지금까지는 아무 데도 못 적었다.
    _noteController = TextEditingController(text: data?['note'] ?? '');
    _timeLabelController = TextEditingController();
  }

  String get _whenKey =>
      widget.isArrival ? 'scheduled_arrival' : 'scheduled_departure';

  String get _otherWhenKey =>
      widget.isArrival ? 'scheduled_departure' : 'scheduled_arrival';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 시각 표기(오전/오후, 24시간)는 기기 설정을 따른다.
    _timeLabelController.text = _selectedTime == null
        ? ''
        : MaterialLocalizations.of(context).formatTimeOfDay(_selectedTime!);
  }

  void _setTime(TimeOfDay? t) {
    _selectedTime = t;
    _timeLabelController.text = t == null
        ? ''
        : MaterialLocalizations.of(context).formatTimeOfDay(t);
  }

  @override
  void dispose() {
    _dateLabelController.dispose();
    _flightNoController.dispose();
    _airportController.dispose();
    _noteController.dispose();
    _timeLabelController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    // 출발 스텝이면 도착일 +3일부터 선택 가능
    DateTime? notBefore;

    if (!widget.isArrival) {
      final arrivalDate = FlightMoment.parse(
        ref
            .read(registrationFormProvider(widget.programId))
            .arrivalFlight?['scheduled_arrival'],
      ).date;
      if (arrivalDate != null) {
        notBefore = arrivalDate.add(const Duration(days: 3));
      }
    }

    // 수양회 기간을 중심으로 연다. 오늘 날짜로 열면 아무것도 고르지 않고
    // 확인만 눌러도 오늘이 도착일이 되고, 이제 그것이 숙박비가 된다(060).
    final program = ref.read(programByIdProvider(widget.programId)).valueOrNull;
    final window = FlightDateWindow.of(
      start: DateTime.tryParse('${program?['start_date'] ?? ''}'),
      end: DateTime.tryParse('${program?['end_date'] ?? ''}'),
      isArrival: widget.isArrival,
      chosen: _selectedDate,
      notBefore: notBefore,
      fallback: DateTime.now(),
    );

    final picked = await showDatePicker(
      context: context,
      initialDate: window.initial,
      firstDate: window.first,
      lastDate: window.last,
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = picked;
      _dateLabelController.text = _formatDate(picked);
      _whenTouched = true;
    });
    _saveToProvider();
  }

  // 예정 시각. 공항 현지 시각을 고른다. 날짜를 먼저 골라야 한다.
  Future<void> _pickTime() async {
    if (_selectedDate == null) {
      await _pickDate();
      if (_selectedDate == null || !mounted) return;
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _setTime(picked);
      _whenTouched = true;
    });
    _saveToProvider();
  }

  // 항공편 번호로 정보 자동 조회
  Future<void> _searchFlight() async {
    final flightNo = _flightNoController.text.trim();
    if (flightNo.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchError = null;
    });

    final info = await FlightApiService.fetchFlightInfo(flightNo);

    if (!mounted) return;

    if (info == null) {
      final msg = AppLocalizations.of(context)!.flightNotFound;
      setState(() {
        _searchError = msg;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _flightInfo = info;
      _isSearching = false;

      _airportController.text = widget.isArrival
          ? info.arrivalAirport
          : info.departureAirport;
      // 조회 서비스는 현지 시각을 준다. 기기 시간대로 바꾸지 않는다.
      final found = FlightMoment.fromLookup(
        widget.isArrival ? info.scheduledArrival : info.scheduledDeparture,
      );
      // 조회는 **오늘 운항하는 편**을 돌려준다. 날짜를 이미 골랐으면
      // 그 날짜를 지키고 시각만 가져온다 — 예전에는 날짜가 오늘로 바뀌었다.
      if (found.date != null) {
        if (_selectedDate == null) {
          _selectedDate = found.date;
          _dateLabelController.text = _formatDate(found.date);
        }
        _setTime(found.time);
        _whenTouched = true;
      }
    });

    _saveToProvider();
  }

  void _saveToProvider() {
    // 이 쪽 시각: 고친 적이 있으면 날짜+시각으로 새로 적고, 아니면 원래 문자열.
    final when = _whenTouched
        ? FlightMoment(_selectedDate, _selectedTime).toStorage()
        : _original?[_whenKey];
    // 반대쪽 시각(도착편의 출발 시각 등)은 이 화면에서 받지 않는다.
    // 조회했으면 그 값, 아니면 원래 값을 지킨다 — 예전에는 null 로 지웠다.
    final otherLookup = widget.isArrival
        ? _flightInfo?.scheduledDeparture
        : _flightInfo?.scheduledArrival;
    final other = otherLookup != null
        ? FlightMoment.fromLookup(otherLookup).toStorage()
        : _original?[_otherWhenKey];
    final flightData = {
      'flight_no': _flightNoController.text.trim(),
      // 항공편 조회 결과가 없으면 airline은 빈 문자열로 유지
      'airline': _flightInfo?.airline ?? '',
      // 공항은 항상 컨트롤러(직접 입력 포함) 값 우선 사용
      'arrival_airport': widget.isArrival
          ? _airportController.text.trim()
          : (_flightInfo?.arrivalAirport ?? ''),
      'departure_airport': widget.isArrival
          ? (_flightInfo?.departureAirport ?? '')
          : _airportController.text.trim(),
      // 날짜와 시각. 공항 현지 시각, 시간대 표기 없이(flight_moment.dart).
      _whenKey: when,
      _otherWhenKey: other,
      'terminal': _flightInfo?.terminal,
      // 적어 둔 설명. 예: "EZE 도착 후 버스 4시간" — 도착 공항과 수양회
      // 장소가 다를 때 담당자가 이것만 보고 배차를 짠다.
      'note': _noteController.text.trim(),
      // 예매 전이면 이 값이 참이다. 서버의 flight_confirmed() 가 이 값을 보고
      // 확정 항공편에서 제외한다(021).
      'estimated': _estimated,
    };

    final notifier = ref.read(
      registrationFormProvider(widget.programId).notifier,
    );
    if (widget.isArrival) {
      notifier.updateArrivalFlight(flightData);
    } else {
      notifier.updateDepartureFlight(flightData);
    }
  }

  bool get _hasFlightData =>
      _flightNoController.text.trim().isNotEmpty ||
      _airportController.text.trim().isNotEmpty ||
      _selectedDate != null ||
      _estimated;

  // 동일 국가 참가자용: 항공편 생략 안내 + '추가' 버튼
  Widget _buildSkipCard(AppLocalizations l10n, String label) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 32),
        Icon(Icons.directions_car_outlined, size: 56, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text(
          l10n.flightSkipTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.flightSkipBody(label),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.flightSkipAdd),
          onPressed: () => setState(() => _addFlightAnyway = true),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!widget.enabled) {
      return Center(child: Text(l10n.sectionDisabled));
    }

    final label = widget.isArrival ? l10n.flightArrival : l10n.flightDeparture;
    final theme = Theme.of(context);

    // 동일 국가 참가자: 아직 추가 안 했고 입력값도 없으면 생략 카드 표시
    if (widget.sameCountryAsHost && !_addFlightAnyway && !_hasFlightData) {
      return _buildSkipCard(l10n, label);
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.flightInfoTitle(label),
          style: theme.textTheme.titleSmall?.copyWith(color: Colors.grey[600]),
        ),
        // 동일 국가인데 항공편을 연 경우: 다시 생략하기 링크
        if (widget.sameCountryAsHost) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.close, size: 16),
              label: Text(l10n.flightSkipCollapse),
              onPressed: () {
                _flightNoController.clear();
                _airportController.clear();
                _dateLabelController.clear();
                setState(() {
                  _setTime(null);
                  _whenTouched = true;
                  _selectedDate = null;
                  _flightInfo = null;
                  _searchError = null;
                  _estimated = false;
                  _addFlightAnyway = false;
                });
                _saveToProvider();
              },
            ),
          ),
        ],
        const SizedBox(height: 16),
        // ── 날짜 선택 (첫 번째 필드) ──────────────────────
        TextField(
          readOnly: true,
          controller: _dateLabelController,
          decoration: InputDecoration(
            labelText: l10n.flightDateLabel(label),
            hintText: l10n.flightPickDate,
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: _pickDate,
            ),
          ),
          onTap: _pickDate,
        ),

        // ── 아직 예매 전 ─────────────────────────────────
        // 날짜만 받는다. 항공권을 사기 전에도 대략의 일정을 남길 수 있어야
        // 주최 측이 픽업 규모와 숙박 일수를 가늠한다.
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _estimated,
          onChanged: (v) {
            setState(() {
              _estimated = v ?? false;
              if (_estimated) {
                // 예매 전으로 바꾸면 조회 결과와 항공편 정보를 지운다.
                // 남겨 두면 "예상"이라면서 편명이 붙어 있는 상태가 된다.
                _flightNoController.clear();
                _airportController.clear();
                // 예매 전이면 시각을 모른다. 날짜만 남긴다.
                if (_selectedTime != null) {
                  _setTime(null);
                  _whenTouched = true;
                }
                _flightInfo = null;
                _searchError = null;
              }
            });
            _saveToProvider();
          },
          title: Text(l10n.flightNotBookedYet),
          subtitle: Text(
            l10n.flightNotBookedYetHint,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ),

        if (_estimated) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: Colors.orange[800]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.flightEstimatedNotice,
                    style: TextStyle(fontSize: 12, color: Colors.orange[900]),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 12),
          // ── 항공편 번호 + 자동 조회 ───────────────────────
          TextField(
            controller: _flightNoController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l10n.flightNumber,
              hintText: l10n.flightNumberHint,
              suffixIcon: _isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.search),
                      tooltip: l10n.flightAutoSearch,
                      onPressed: _searchFlight,
                    ),
            ),
            onChanged: (_) => _saveToProvider(),
          ),
          if (_searchError != null) ...[
            const SizedBox(height: 8),
            Text(
              _searchError!,
              style: TextStyle(color: Colors.orange[700], fontSize: 12),
            ),
          ],
          if (_flightInfo != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_flightInfo!.airline} (${_flightInfo!.flightNo})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_flightInfo!.departureAirport} → ${_flightInfo!.arrivalAirport}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  if (_flightInfo!.status != null)
                    Text(
                      l10n.flightStatus('${_flightInfo!.status}'),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // ── 공항 ─────────────────────────────────────────
          TextField(
            controller: _airportController,
            decoration: InputDecoration(
              labelText: l10n.flightAirportLabel(label),
              hintText: l10n.flightAutoFillHint,
            ),
            onChanged: (_) => _saveToProvider(),
          ),
          const SizedBox(height: 12),
          // ── 덧붙일 말 ─────────────────────────────────────
          // 도착 공항이 수양회 장소와 멀거나, 오는 길이 한 번에 끝나지 않는
          // 경우가 많다. 그것을 적을 데가 없었다.
          TextField(
            controller: _noteController,
            maxLines: 2,
            maxLength: 200,
            decoration: InputDecoration(
              labelText: l10n.flightNoteLabel,
              hintText: l10n.flightNoteHint,
            ),
            onChanged: (_) => _saveToProvider(),
          ),
          const SizedBox(height: 12),
          // ── 예정 시각 ─────────────────────────────────────
          // 시각 선택기로 고른다. 예전에는 글자를 칠 수 있는 칸이었는데,
          // 친 글자를 저장 코드가 읽지 않아 시각이 하나도 남지 않았다.
          TextField(
            readOnly: true,
            controller: _timeLabelController,
            decoration: InputDecoration(
              labelText: l10n.flightTimeLabel(label),
              hintText: l10n.flightPickTime,
              suffixIcon: _selectedTime == null
                  ? IconButton(
                      icon: const Icon(Icons.schedule),
                      onPressed: _pickTime,
                    )
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: l10n.travelTimeNone,
                      onPressed: () {
                        setState(() {
                          _setTime(null);
                          _whenTouched = true;
                        });
                        _saveToProvider();
                      },
                    ),
            ),
            onTap: _pickTime,
          ),
        ],
      ],
    );
  }
}
