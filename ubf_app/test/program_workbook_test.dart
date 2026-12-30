import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/features/dashboard/export/program_workbook.dart';
import 'package:mana/l10n/app_localizations_ko.dart';

// 대시보드의 모든 표를 엑셀 한 파일로. 실제로 파일을 만들어 다시 읽어 본다.

final l10n = AppLocalizationsKo();

final _program = {
  'name': 'Conf 2027',
  'currency': 'USD',
  'program_type': 'international',
  'host_country': 'AR',
};

final _regs = <Map<String, dynamic>>[
  {
    'id': 'r1',
    'real_name': 'Paulo Silva',
    'bible_name': 'Paulo',
    'country': 'BR',
    'gender': 'M',
    'age': 40,
    'phone': '+5511999',
    'submitted': true,
    'amount_due': '450.00',
    'payment': {'status': 'confirmed', 'amount': '450.00'},
    'arrival_flight': {
      'flight_no': 'LA8140',
      'arrival_airport': 'ezeiza',
      'scheduled_arrival': '2027-01-20T09:30',
    },
    'arrival_confirmed': true,
    'departure_flight': {
      'flight_no': 'LA8141',
      'departure_airport': 'EZE',
      'scheduled_departure': '2027-01-26T22:00',
    },
    'departure_confirmed': true,
    'study_languages': ['pt', 'es'],
    'arrival_greeter': 'Marcos',
    'arrival_pickup_by': 'Juan (van)',
    'arrival_lodging': 'Casa de Pedro',
    'after_retreat_lodging': 'Hotel Bauen',
    'departure_driver': 'Luis',
    'departure_note': 'Silla de ruedas',
    'companions': [
      {'name': 'Rita', 'gender': 'F', 'age': 38, 'registersSeparately': false},
      {'name': 'Ana', 'registersSeparately': true},
    ],
  },
  {
    'id': 'r2',
    'real_name': 'Hugo',
    'country': 'AR', // 주최국 — 도착 비행에서 빠진다
    'gender': 'M',
    'submitted': false,
    'amount_due': '300.00',
    'payment': {'status': null, 'amount': null},
    'arrival_flight': {
      'flight_no': 'AR1',
      'arrival_airport': 'AEP',
      'scheduled_arrival': '2027-01-20T08:00',
    },
    'arrival_confirmed': true,
  },
];

final _data = WorkbookData(
  program: _program,
  registrations: _regs,
  tours: {
    'tours': [
      {
        'name': 'Iguazú',
        'capacity': 20,
        'signup_count': 2,
        'people': [
          {'real_name': 'Paulo Silva', 'country': 'BR', 'submitted': true},
          {
            'real_name': 'Rita (Paulo)',
            'country': 'BR',
            'is_companion': true,
            'submitted': true,
          },
        ],
      },
    ],
  },
  meals: {
    'people': [
      {'real_name': 'Hugo', 'country': 'AR', 'food_requirements': 'Celíaco'},
    ],
  },
  board: {
    'volunteers': [
      {
        'real_name': 'Paulo',
        'country': 'BR',
        'resources': ['piano'],
      },
    ],
    'roles': [
      {
        'key': 'mc',
        'people': [
          {'real_name': 'Paulo', 'status': 'confirmed', 'is_lead': true},
        ],
      },
    ],
  },
  cancelled: [
    {
      'name': 'Rosa',
      'heads': 1,
      'cancelled_at': '2026-11-18T12:00:00Z',
      'cancelled_by_self': true,
      'cancel_reason_code': 'health',
      'payment': {'status': 'confirmed', 'amount': '600.00'},
    },
  ],
);

List<String> _col(ExportSheet s, String header) {
  final i = s.headers.indexOf(header);
  return [for (final r in s.rows) '${r[i] ?? ''}'];
}

void main() {
  test('맡은 분야의 시트만 — 장부만 맡으면 요약과 취소한 사람만', () {
    expect(sheetsFor(null), WorkbookSheet.values);
    expect(sheetsFor({'ledger'}), [
      WorkbookSheet.summary,
      WorkbookSheet.cancelled,
    ]);
    expect(sheetsFor({'service'}), [
      WorkbookSheet.summary,
      WorkbookSheet.volunteers,
      WorkbookSheet.serviceRoles,
    ]);
  });

  test('요약: 동반자 포함 인원, 외국, 투어, 도착(주최국 제외)', () {
    final s = buildSheets(l10n, _data, [WorkbookSheet.summary]).single;
    final m = {for (final r in s.rows) '${r[0]}': r[1]};
    expect(m['총 인원 (동반자 포함)'], 3); // Paulo + Rita + Hugo (Ana 는 자기 줄)
    expect(m['등록'], 2);
    expect(m['함께 오는 동반자'], 1);
    expect(m['외국에서 오는 사람 (동반자 포함)'], 2);
    expect(m['투어 · Iguazú'], '2 / 20');
    expect(m['도착 인원'], 2); // Paulo + Rita. Hugo 는 주최국
    expect(m['도착 공항 · EZE'], 2);
    expect(m.containsKey('도착 공항 · AEP'), isFalse);
    expect(m['취소한 사람'], 1);
  });

  test('도착 비행 시트: 주최국 사람은 없고, 공항은 코드로 모은다', () {
    final s = buildSheets(l10n, _data, [WorkbookSheet.arrival]).single;
    expect(s.rows, hasLength(1));
    expect(_col(s, '편명'), ['LA8140']);
    expect(_col(s, '공항'), ['EZE']);
    expect(_col(s, '공항 (적은 그대로)'), ['ezeiza']);
    expect(_col(s, '인원'), ['2']);
    expect(_col(s, '시각'), ['2027-01-20 09:30']);
    // EZE 는 칠하지 않는다.
    expect(s.highlightRows, isEmpty);
  });

  test('도착 비행 시트: AEP 로 오는 사람 줄만 노랗게 칠할 줄로 고른다', () {
    final data = WorkbookData(
      program: _program,
      registrations: [
        _regs[0],
        {
          ..._regs[0],
          'id': 'r9',
          'real_name': 'Ana',
          'arrival_flight': {
            'flight_no': 'LA441',
            'arrival_airport': 'Aeroparque',
            'scheduled_arrival': '2027-01-21T11:10',
          },
        },
      ],
    );
    final s = buildSheets(l10n, data, [WorkbookSheet.arrival]).single;
    final aep = _col(s, '공항').indexOf('AEP');
    expect(aep, isNonNegative);
    expect(s.highlightRows, {aep});
  });

  // 담당자가 도착·출발 표에 적는 칸(086~088)이 파일에 하나도 안 나왔다
  // (2026-12). 공항에서 누가 맞이하는지, 수양회 전까지 어디서 묵는지.
  test('도착·출발 시트에 맞이·픽업·숙소·공항까지·특이사항이 나온다', () {
    final arr = buildSheets(l10n, _data, [WorkbookSheet.arrival]).single;
    expect(_col(arr, l10n.colGreeter), ['Marcos']);
    expect(_col(arr, l10n.colPickupBy), ['Juan (van)']);
    expect(_col(arr, l10n.colBeforeLodging), ['Casa de Pedro']);
    final dep = buildSheets(l10n, _data, [WorkbookSheet.departure]).single;
    expect(_col(dep, l10n.colAfterLodging), ['Hotel Bauen']);
    expect(_col(dep, l10n.colDepartureDriver), ['Luis']);
    expect(_col(dep, l10n.colDepartureNote), ['Silla de ruedas']);
  });

  test('참가자 명단 시트에 공부 언어와 담당자가 적은 칸이 모두 나온다', () {
    final s = buildSheets(l10n, _data, [WorkbookSheet.roster]).single;
    // 국가순: Hugo(AR) 가 먼저, Paulo(BR) 가 다음.
    String paulo(String h) => _col(s, h)[1];
    expect(paulo(l10n.colStudyLang), 'Português · Español');
    expect(paulo(l10n.colGreeter), 'Marcos');
    expect(paulo(l10n.colPickupBy), 'Juan (van)');
    expect(paulo(l10n.colBeforeLodging), 'Casa de Pedro');
    expect(paulo(l10n.colAfterLodging), 'Hotel Bauen');
    expect(paulo(l10n.colDepartureDriver), 'Luis');
    expect(paulo(l10n.colDepartureNote), 'Silla de ruedas');
    for (final r in s.rows) {
      expect(r.length, s.headers.length);
    }
  });

  test('입금·동반자·투어·봉사·취소 시트의 값', () {
    final sheets = {
      for (final s in buildSheets(l10n, _data, WorkbookSheet.values))
        s.title: s,
    };
    // 국가 → 지부 → 이름: Argentina(Hugo) 가 Brazil(Paulo) 보다 앞.
    expect(_col(sheets['입금 현황']!, '입금 상태'), ['미납', '확인']);
    expect(_col(sheets['동반자']!, '따로 등록'), ['', '예']);
    expect(_col(sheets['투어 신청 상황']!, '구분'), ['본인', '동반자']);
    expect(_col(sheets['봉사 자원자']!, '할 수 있는 일'), ['피아노']);
    expect(_col(sheets['봉사 역할']!, '팀장'), ['예']);
    expect(_col(sheets['취소한 사람']!, '이유'), ['건강']);
    expect(_col(sheets['참가자 명단']!, '입금 상태'), ['미등록', '확인']);
    expect(_col(sheets['참가자 명단']!, '본명'), ['Hugo', 'Paulo Silva']);
  });

  test('한 파일에 시트 여럿 — 열면 요약이 먼저, 빈 Sheet1 은 없다', () {
    final bytes = encodeWorkbook(
      buildSheets(l10n, _data, WorkbookSheet.values),
    )!;
    final book = Excel.decodeBytes(bytes);
    expect(book.tables.keys.first, '요약');
    expect(book.tables.keys, isNot(contains('Sheet1')));
    expect(book.tables.keys, hasLength(WorkbookSheet.values.length));
    // 숫자는 숫자로 들어가야 엑셀에서 합계를 낸다. 전화번호는 글자로.
    final pay = book.tables['입금 현황']!;
    expect(pay.rows[2][3]?.value, isNot(isA<TextCellValue>()));
    expect(pay.rows[2][3]?.value.toString(), '450');
    final arr = book.tables['도착 비행']!;
    expect(arr.rows[1][8]?.value.toString(), '+5511999');
  });

  test('하나씩: 시트 하나짜리 파일', () {
    final bytes = encodeWorkbook(
      buildSheets(l10n, _data, [WorkbookSheet.meals]),
    )!;
    final book = Excel.decodeBytes(bytes);
    expect(book.tables.keys, ['식사 제한']);
    expect(book.tables['식사 제한']!.rows[1][3]?.value.toString(), 'Celíaco');
  });
}
