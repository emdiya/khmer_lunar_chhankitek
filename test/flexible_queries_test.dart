import 'dart:convert';

import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';
import 'package:test/test.dart';

void main() {
  test('inclusive ranges cross leap days and year boundaries', () {
    final days = KhmerLunar.range(
      DateTime.utc(2000, 2, 28, 23),
      DateTime(2000, 3, 1, 1),
    );
    expect(days.map((day) => day.isoDate), [
      '2000-02-28',
      '2000-02-29',
      '2000-03-01',
    ]);
    expect(() => days.clear(), throwsUnsupportedError);
    expect(
      KhmerLunar.range(
        DateTime(2025, 12, 31),
        DateTime(2026, 1, 1),
      ).map((day) => day.isoDate),
      ['2025-12-31', '2026-01-01'],
    );
    expect(KhmerLunar.range(DateTime(1900), DateTime(1900)).length, 1);
    expect(
      KhmerLunar.range(DateTime(2100, 12, 31), DateTime(2100, 12, 31)).length,
      1,
    );
  });

  test('ranges validate both endpoints and ordering', () {
    expect(
      () => KhmerLunar.range(DateTime(2026, 2), DateTime(2026)),
      throwsRangeError,
    );
    expect(
      () => KhmerLunar.range(DateTime(1899), DateTime(1900)),
      throwsA(isA<InvalidYearRangeException>()),
    );
    expect(
      () => KhmerLunar.range(DateTime(2100), DateTime(2101)),
      throwsA(isA<InvalidYearRangeException>()),
    );
  });

  test('JSON output encodes nested values and isolates mutations', () {
    final day = KhmerLunar.fromIsoDate('2026-04-16');
    final json = jsonDecode(jsonEncode(day)) as Map<String, dynamic>;
    expect(json['date'], '2026-04-16');
    expect(json['phase'], 'waning');
    expect(json['phaseDay'], 14);
    expect(json['lunarMonth']['name'], 'ចេត្រ');
    expect(json['formatted'], day.formatted);
    expect(json['isNewMoon'], isTrue);
    final map = day.toJson();
    (map['lunarMonth'] as Map<String, Object>)['name'] = 'changed';
    expect(day.lunarMonth.name, 'ចេត្រ');
    expect(day.toJson()['lunarMonth'], day.lunarMonth.toJson());
    expect(KhmerLunar.fromIsoDate('2026-01-03').phaseDay, 15);
    expect(KhmerLunar.fromIsoDate('2026-04-17').phaseDay, 1);
  });

  test('same civil day ignores reversed time fields and UTC flags', () {
    final days = KhmerLunar.range(
      DateTime.utc(2026, 4, 16, 23, 59),
      DateTime(2026, 4, 16),
    );
    expect(days.map((day) => day.isoDate), ['2026-04-16']);
  });

  test('range supports calendar grids across non-leap century February', () {
    final days = KhmerLunar.range(DateTime(2100, 2, 27), DateTime(2100, 3, 2));
    expect(days.map((day) => day.isoDate), [
      '2100-02-27',
      '2100-02-28',
      '2100-03-01',
      '2100-03-02',
    ]);
    final april = KhmerLunar.range(DateTime(2026, 4), DateTime(2026, 4, 30));
    expect(april.length, 30);
    expect(
      april.where((day) => day.isUposatha).map((day) => day.isoDate),
      KhmerLunar.month(
        2026,
        4,
      ).where((day) => day.isUposatha).map((day) => day.isoDate),
    );
    expect(() => april[0] = april[1], throwsUnsupportedError);
  });

  test('range rejects either endpoint outside either supported boundary', () {
    for (final outside in [DateTime(1899, 12, 31), DateTime(2101)]) {
      expect(
        () => KhmerLunar.range(outside, DateTime(2026)),
        throwsA(isA<InvalidYearRangeException>()),
      );
      expect(
        () => KhmerLunar.range(DateTime(2026), outside),
        throwsA(isA<InvalidYearRangeException>()),
      );
    }
  });

  test('day JSON has the complete stable export schema', () {
    final day = KhmerLunar.fromIsoDate('2026-04-16');
    expect(jsonDecode(jsonEncode(day)), {
      'date': '2026-04-16',
      'lunarDay': 29,
      'phase': 'waning',
      'phaseDay': 14,
      'lunarMonth': {
        'index': 5,
        'name': 'ចេត្រ',
        'isLeapMonth': false,
        'lengthDays': 29,
      },
      'khmerMonth': 'ចេត្រ',
      'isUposatha': true,
      'isFullMoon': false,
      'isNewMoon': true,
      'beYear': 2569,
      'isKorDay': false,
      'formatted': 'ថ្ងៃព្រហស្បតិ៍ ១៤រោច ខែចេត្រ ឆ្នាំមមី អដ្ឋស័ក ព.ស.២៥៦៩',
    });
    final map = day.toJson()..['date'] = 'changed';
    expect(map['date'], 'changed');
    expect(day.toJson()['date'], '2026-04-16');
  });

  test('month JSON preserves repeated Asadh identity and isolates maps', () {
    for (final (date, index) in [('2026-06-15', 13), ('2026-07-15', 14)]) {
      final month = KhmerLunar.fromIsoDate(date).lunarMonth;
      final decoded = jsonDecode(jsonEncode(month)) as Map<String, dynamic>;
      expect(decoded, {
        'index': index,
        'name': month.name,
        'isLeapMonth': true,
        'lengthDays': 30,
      });
      month.toJson().clear();
      expect(month.toJson(), decoded);
    }
  });

  test('range exports directly as a JSON array at supported boundaries', () {
    for (final date in [DateTime(1900), DateTime(2100, 12, 31)]) {
      final days = KhmerLunar.range(date, date);
      final decoded = jsonDecode(jsonEncode(days)) as List<dynamic>;
      expect(decoded.single['date'], formatIsoDate(date));
      expect(decoded.single['lunarMonth'], isA<Map<String, dynamic>>());
    }
  });

  test('phaseDay resets and reaches both short and long waning month ends', () {
    final days = KhmerLunar.range(DateTime(2026), DateTime(2026, 12, 31));
    final waxing = <int>{};
    final waning = <int>{};
    final newMoonPhaseDays = <int>{};
    for (var i = 0; i < days.length; i++) {
      final day = days[i];
      (day.phase == LunarPhase.waxing ? waxing : waning).add(day.phaseDay);
      if (day.isFullMoon) expect(day.phaseDay, 15);
      if (day.isNewMoon) newMoonPhaseDays.add(day.phaseDay);
      if (i == 0) continue;
      final previous = days[i - 1];
      if (previous.isFullMoon || previous.isNewMoon) {
        expect(day.phaseDay, 1, reason: day.isoDate);
        expect(day.phase, isNot(previous.phase));
      } else {
        expect(day.phaseDay, previous.phaseDay + 1, reason: day.isoDate);
      }
    }
    expect(waxing, Set.of(List.generate(15, (i) => i + 1)));
    expect(waning, Set.of(List.generate(15, (i) => i + 1)));
    expect(newMoonPhaseDays, {14, 15});
  });
}
