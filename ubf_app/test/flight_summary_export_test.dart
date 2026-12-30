import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana/core/utils/arrival_tally.dart';
import 'package:mana/core/utils/table_export.dart';
import 'package:mana/features/dashboard/export/flight_summary_export.dart';
import 'package:mana/features/dashboard/export/program_workbook.dart';
import 'package:mana/l10n/app_localizations_ko.dart';
import 'package:intl/date_symbol_data_local.dart';

// 도착·출발 보기에서 내보낼 때 명단 앞에 붙는 셈 — 공항별, 날짜별,
// 날짜·시각별.

final l10n = AppLocalizationsKo();

Map<String, dynamic> _p(
  String name,
  String country, {
  String? flight,
  String? airport,
  String? when,
  bool confirmed = true,
  int companions = 0,
}) => {
  'real_name': name,
  'country': country,
  'branch': 'B',
  'arrival_flight': {
    'flight_no': ?flight,
    'arrival_airport': ?airport,
    'scheduled_arrival': ?when,
  },
  'arrival_confirmed': confirmed,
  'companions': [
    for (var i = 0; i < companions; i++)
      {'name': 'c$i', 'registersSeparately': false},
  ],
};

final _rows = [
  _p(
    'Paulo',
    'BR',
    flight: 'LA8140',
    airport: 'ezeiza',
    when: '2027-01-20T09:30',
    companions: 2,
  ),
  _p('Ana', 'BR', flight: 'LA8140', airport: 'EZE', when: '2027-01-20T09:30'),
  _p('Carlos', 'CL', flight: 'LA441', airport: 'AEP', when: '2027-01-21T11:10'),
  // 날짜만 — 00:00 은 모르는 시각.
  _p('Dani', 'MX', airport: 'EZE', when: '2027-01-21T00:00', confirmed: false),
  _p('Eva', 'US', confirmed: false),
];

List<String> _col(ExportSheet s, String header) {
  final i = s.headers.indexOf(header);
  return [for (final r in s.rows) '${r[i] ?? ''}'];
}

void main() {
  // PDF 글꼴을 rootBundle 에서 읽는다.
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('ko'));

  test('시각 열쇠: 00:00 과 빈 값은 모르는 시각', () {
    expect(legTimeKey(_rows[0], FlightLeg.arrival), '09:30');
    expect(legTimeKey(_rows[3], FlightLeg.arrival), '');
    expect(legTimeKey(_rows[4], FlightLeg.arrival), '');
  });

  test('공항별·날짜별에 합계 줄', () {
    final sheets = flightSummarySheets(l10n, 'ko', _rows, FlightLeg.arrival);
    expect(sheets.map((s) => s.title), ['공항별', '날짜별', '날짜·시각별']);
    final byAirport = sheets[0];
    expect(_col(byAirport, '공항'), ['EZE', 'AEP', '공항 미기재', '합계']);
    expect(_col(byAirport, '인원'), ['5', '1', '1', '7']);
    expect(_col(byAirport, '예상 (미예매)'), ['1', '0', '1', '2']);
    final byDay = sheets[1];
    expect(_col(byDay, '날짜'), [
      '2027-01-20 (수)',
      '2027-01-21 (목)',
      '날짜 미기재',
      '합계',
    ]);
    expect(_col(byDay, '공항별 인원')[1], 'AEP 1 · EZE 1');
  });

  test('날짜·시각별: 같은 날·시각·공항은 한 줄, 편명과 사람을 모은다', () {
    final slot = flightSummarySheets(l10n, 'ko', _rows, FlightLeg.arrival)[2];
    expect(_col(slot, '시각'), ['09:30', '11:10', '시각 미기재', '시각 미기재']);
    expect(_col(slot, '공항'), ['EZE', 'AEP', 'EZE', '공항 미기재']);
    expect(_col(slot, '편명'), ['LA8140', 'LA441', '', '']);
    expect(_col(slot, '인원'), ['4', '1', '1', '1']);
    // 국가 → 지부 → 이름 순, 동반자는 +n.
    expect(_col(slot, '사람')[0], 'Ana, Paulo +2');
    expect(_col(slot, '예상 (미예매)'), ['', '', '1', '1']);
  });

  test('날짜·시각별: 도착은 맞이하는 분을 묶음마다 적는다', () {
    final rows = [
      {..._rows[0], 'arrival_greeter': '김목자'},
      {..._rows[1], 'arrival_greeter': ' 김목자 '},
      {..._rows[2], 'arrival_greeter': 'Pedro'},
      _rows[3],
      _rows[4],
    ];
    final slot = flightSummarySheets(l10n, 'ko', rows, FlightLeg.arrival)[2];
    // 맞이 칸은 사람 칸 바로 앞.
    expect(slot.headers.indexOf('맞이') + 1, slot.headers.indexOf('사람'));
    // 같은 분은 한 번만, 안 적힌 묶음은 빈칸.
    expect(_col(slot, '맞이'), ['김목자', 'Pedro', '', '']);
  });

  test('날짜·시각별: 출발에는 맞이 칸이 없다', () {
    final slot = flightSummarySheets(l10n, 'ko', _rows, FlightLeg.departure)[2];
    expect(slot.headers, isNot(contains('맞이')));
  });

  test('엑셀: 셈 시트 셋 다음 명단', () {
    final sheets = [
      ...flightSummarySheets(l10n, 'ko', _rows, FlightLeg.arrival),
      const ExportSheet(
        '명단',
        ['이름'],
        [
          ['Ana'],
        ],
      ),
    ];
    final book = Excel.decodeBytes(encodeWorkbook(sheets)!);
    expect(book.tables.keys, ['공항별', '날짜별', '날짜·시각별', '명단']);
    expect(book.tables['공항별']!.rows.last[1]?.value.toString(), '7');
  });

  test('AEP 를 알아본다 — 코드, 이름, 괄호', () {
    expect(isAeroparque('AEP'), isTrue);
    expect(isAeroparque('aeroparque'), isTrue);
    expect(isAeroparque('Buenos Aires ( AEP)'), isTrue);
    expect(isAeroparque('ezeiza'), isFalse);
    expect(isAeroparque(null), isFalse);
  });

  test('엑셀: AEP 줄은 노란 바탕 — 셈 시트와 명단 모두, 빈 칸까지', () {
    final sheets = [
      ...flightSummarySheets(l10n, 'ko', _rows, FlightLeg.arrival),
      const ExportSheet(
        '명단',
        ['이름', '공항', '맞이'],
        [
          ['Ana', 'EZE', ''],
          ['Carlos', 'AEP', ''],
        ],
        highlightRows: {1},
      ),
    ];
    // 셈 시트에서 AEP 줄을 고른다: 공항별 1번(EZE 다음), 날짜·시각별 1번.
    expect(sheets[0].highlightRows, {1});
    expect(sheets[1].highlightRows, isEmpty);
    expect(sheets[2].highlightRows, {1});

    final book = Excel.decodeBytes(encodeWorkbook(sheets)!);
    String? fill(String sheet, int row, int col) => book.tables[sheet]!
        .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row))
        .cellStyle
        ?.backgroundColor
        .colorHex;
    bool yellow(String sheet, int row, int col) =>
        (fill(sheet, row, col) ?? '').toUpperCase().endsWith('FFF176');
    // 머리글이 0번 줄이라 시트의 줄 번호는 하나씩 밀린다.
    expect(yellow('공항별', 2, 0), isTrue);
    expect(yellow('공항별', 1, 0), isFalse);
    expect(yellow('날짜·시각별', 2, 2), isTrue);
    expect(yellow('명단', 2, 0), isTrue);
    // 값이 없는 칸도 칠해 줄이 끊기지 않는다.
    expect(yellow('명단', 2, 2), isTrue);
    expect(yellow('명단', 1, 0), isFalse);
  });

  test('PDF: 셈 표를 명단 앞에 넣어도 만들어진다', () async {
    final bytes = await TableExport.buildPdf(
      title: '도착 비행',
      subtitle: 'T',
      headers: ['이름'],
      rows: [
        ['Ana'],
      ],
      listTitle: '명단',
      before: const [
        PdfSection(
          '공항별',
          ['공항', '인원'],
          [
            ['EZE', '5'],
          ],
        ),
      ],
    );
    expect(bytes.length, greaterThan(1000));
  });
}
