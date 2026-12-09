// 명단 표를 칼럼으로 줄 세우는 값 (057)
//
// **글자로 견주면 조용히 틀린다.** "9" 는 "41" 보다 크고, 그러면 아홉 살이
// 마흔한 살보다 뒤에 선다. 담당자는 화면이 고장 났다고 여기지, 정렬 방식을
// 의심하지 않는다. 그래서 화면 밖으로 빼서 여기서 지킨다.

import 'package:flutter_test/flutter_test.dart';
import 'package:mana/core/utils/roster_sort.dart';

List<Map<String, dynamic>> sortedBy(
  List<Map<String, dynamic>> rows,
  String Function(Map<String, dynamic>) key,
) => [...rows]..sort((a, b) => key(a).compareTo(key(b)));

void main() {
  test('나이는 글자가 아니라 수로 선다', () {
    final rows = [
      {'real_name': 'c', 'gender': 'M', 'age': 41},
      {'real_name': 'a', 'gender': 'M', 'age': 9},
      {'real_name': 'b', 'gender': 'M', 'age': 100},
    ];
    final out = sortedBy(rows, rosterAgeKey).map((r) => r['age']).toList();
    expect(out, [9, 41, 100]);
  });

  test('성별로 묶고 그 안에서 나이순', () {
    final rows = [
      {'gender': 'F', 'age': 20},
      {'gender': 'M', 'age': 60},
      {'gender': 'F', 'age': 70},
      {'gender': 'M', 'age': 30},
    ];
    final out = sortedBy(
      rows,
      rosterAgeKey,
    ).map((r) => '${r['gender']}${r['age']}').toList();
    expect(out, ['F20', 'F70', 'M30', 'M60']);
  });

  test('나이를 안 적은 사람은 맨 뒤', () {
    // 0 으로 두면 갓난아기처럼 맨 앞에 서고, 담당자가 그 줄부터 본다.
    final rows = [
      {'gender': 'M', 'age': null},
      {'gender': 'M', 'age': 70},
      {'gender': 'M', 'age': 20},
    ];
    final out = sortedBy(rows, rosterAgeKey).map((r) => r['age']).toList();
    expect(out, [20, 70, null]);
  });

  test('이름은 세례명이 먼저, 없으면 본명', () {
    expect(
      rosterNameKey({'bible_name': 'Marcos', 'real_name': 'Kim'}),
      'marcos',
    );
    expect(rosterNameKey({'bible_name': '', 'real_name': 'Kim'}), 'kim');
    expect(rosterNameKey({'real_name': 'Kim'}), 'kim');
  });

  test('이름순은 화면에 보이는 이름으로, 대소문자·악센트 없이', () {
    // 세례명 칸에 '-' 만 적은 사람은 화면에 본명이 나온다. 키도 본명이다.
    expect(
      rosterNameKey({'bible_name': '-', 'real_name': 'Shirley Coronel'}),
      'shirley coronel',
    );
    expect(rosterNameKey({'bible_name': 'Ángel'}), 'angel');
    expect(rosterNameKey({'account_name': 'Pepe'}), 'pepe');
    final names = ['Shirley', 'andrés', 'Ángel', 'Abraham', 'Andrés', 'brian'];
    final rows =
        [
          for (final n in names) {'bible_name': n},
        ]..sort(
          (a, b) => compareRosterKeys(
            rosterNameKey(a),
            rosterNameKey(b),
            ascending: true,
          ),
        );
    expect(
      [for (final r in rows) rosterNameKey(r)],
      ['abraham', 'andres', 'andres', 'angel', 'brian', 'shirley'],
    );
  });

  test('입금은 미납이 위로, 같은 상태면 낼 돈이 많은 쪽이 먼저', () {
    // 이 칸을 누르는 까닭은 받을 돈을 찾기 위해서다.
    final rows = [
      {
        'amount_due': 200,
        'payment': {'status': 'confirmed', 'amount': 200},
      },
      {
        'amount_due': 300,
        'payment': {'status': null, 'amount': 0},
      },
      {
        'amount_due': 900,
        'payment': {'status': null, 'amount': 0},
      },
    ];
    final out = sortedBy(
      rows,
      rosterPayKey,
    ).map((r) => r['amount_due']).toList();
    expect(out.first, 900, reason: '가장 많이 받을 사람이 위에 없다');
    expect(out.last, 200, reason: '완납한 사람이 위로 왔다');
  });

  test('나라는 표시명으로 선다', () {
    // 저장값은 ISO 다. 코드로 견주면 화면 순서와 달라 보인다.
    expect(rosterCountryKey({'country': 'AR'}), 'argentina');
    expect(rosterCountryKey({'country': null}), '');
  });

  // ── 머리글로 줄 세우기를 고치며 더한 것 ──

  test('전화번호는 숫자만 견준다 — 적은 모양에 흔들리지 않는다', () {
    expect(rosterPhoneKey({'phone': '+54 9 11 3012-3113'}), '5491130123113');
    expect(rosterPhoneKey({'phone': null}), '');
  });

  test('숙박비는 수로 선다', () {
    final rows = [
      {'hotel_cost': '300'},
      {'hotel_cost': 45},
      {'hotel_cost': '1200.5'},
    ];
    final out = [...rows]
      ..sort(
        (a, b) => compareRosterKeys(
          rosterHotelKey(a),
          rosterHotelKey(b),
          ascending: true,
        ),
      );
    expect(out.map((r) => '${r['hotel_cost']}').toList(), [
      '45',
      '300',
      '1200.5',
    ]);
  });

  test('빈 값은 오름차순이든 내림차순이든 맨 뒤', () {
    final keys = ['b', '', 'a', '', 'c'];
    final up = [...keys]
      ..sort((a, b) => compareRosterKeys(a, b, ascending: true));
    final down = [...keys]
      ..sort((a, b) => compareRosterKeys(a, b, ascending: false));
    expect(up, ['a', 'b', 'c', '', '']);
    expect(down, ['c', 'b', 'a', '', '']);
  });

  test('내보내기 순서: 국가 → 지부 → 이름, 빈 값은 맨 뒤', () {
    final rows = <Map<String, dynamic>>[
      {'real_name': 'Zoe', 'country': 'BR', 'branch': 'São Paulo'},
      {'real_name': 'Ana', 'country': 'BR', 'branch': 'Campinas'},
      {'real_name': 'Bruno', 'country': 'BR', 'branch': 'São Paulo'},
      {'real_name': 'Hugo', 'country': 'AR', 'branch': 'La Plata'},
      {'real_name': 'Kim', 'country': null, 'branch': 'Seoul'},
      {'real_name': 'Ivo', 'country': 'AR', 'branch': ''},
      // 세례명이 있으면 그것으로 — 화면에 보이는 이름과 같다.
      {
        'real_name': 'Alberto',
        'bible_name': 'Pablo',
        'country': 'BR',
        'branch': 'São Paulo',
      },
      // 이미 표시 이름으로 받은 줄(취소한 사람 명단).
      {'name': 'Carla', 'country': 'BR', 'branch': 'Campinas'},
    ];
    final before = List.of(rows);
    final names = [
      for (final r in sortedForExport(rows)) r['real_name'] ?? r['name'],
    ];
    expect(names, [
      'Hugo', // Argentina · La Plata
      'Ivo', // Argentina · (지부 없음) — 빈 값은 맨 뒤
      'Ana', // Brazil · Campinas
      'Carla',
      'Bruno', // Brazil · São Paulo — Bruno, Pablo, Zoe
      'Alberto',
      'Zoe',
      'Kim', // 나라 없음 — 맨 뒤
    ]);
    expect(rows, before); // 원래 목록은 그대로
  });
}
