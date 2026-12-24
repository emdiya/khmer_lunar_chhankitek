import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';
import 'package:test/test.dart';

void main() {
  test('2027 celebration dates match the documented example', () {
    final dates = KhmerLunar.newYear(2027);
    expect(formatIsoDate(dates.mohaSankranta), '2027-04-14');
    expect(dates.veareakVanabat.map(formatIsoDate), ['2027-04-15']);
    expect(formatIsoDate(dates.veareakLaeungSak), '2027-04-16');
    expect(dates.mohaSankranta, DateTime.utc(2027, 4, 14));
    expect(() => dates.veareakVanabat.clear(), throwsUnsupportedError);
  });

  test('2024 four-day celebration includes both Vanabat dates', () {
    final dates = KhmerLunar.newYear(2024);
    expect(formatIsoDate(dates.mohaSankranta), '2024-04-13');
    expect(dates.veareakVanabat.map(formatIsoDate), [
      '2024-04-14',
      '2024-04-15',
    ]);
    expect(formatIsoDate(dates.veareakLaeungSak), '2024-04-16');
  });

  test('New Year queries validate years and handle supported endpoints', () {
    for (final year in [1899, 2101]) {
      expect(
        () => KhmerLunar.newYear(year),
        throwsA(isA<InvalidYearRangeException>()),
      );
    }
    for (final year in [1900, 2100]) {
      final dates = KhmerLunar.newYear(year);
      expect(dates.mohaSankranta.year, year);
      expect(dates.mohaSankranta.month, 4);
      expect(
        dates.veareakLaeungSak.difference(dates.mohaSankranta).inDays,
        dates.veareakVanabat.length + 1,
      );
    }
  });

  test(
    'all supported New Year sequences are consecutive April civil dates',
    () {
      for (var year = 1900; year <= 2100; year++) {
        final dates = KhmerLunar.newYear(year);
        final sequence = [
          dates.mohaSankranta,
          ...dates.veareakVanabat,
          dates.veareakLaeungSak,
        ];
        expect(sequence.length, anyOf(3, 4), reason: '$year');
        for (var i = 0; i < sequence.length; i++) {
          expect(sequence[i].isUtc, isTrue);
          expect(sequence[i].hour, 0);
          expect(sequence[i].year, year);
          expect(sequence[i].month, 4);
          if (i > 0) expect(sequence[i].difference(sequence[i - 1]).inDays, 1);
        }
      }
    },
  );
}
