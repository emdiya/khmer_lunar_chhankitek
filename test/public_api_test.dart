import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';
import 'package:test/test.dart';

void main() {
  test('civil year date helper has every date exactly once across DST', () {
    for (final year in [2000, 2026, 2100]) {
      final dates = buildYearDateRange(year).toList();
      expect(dates.length, gregorianDaysInYear(year));
      expect(dates.map(formatIsoDate).toSet().length, dates.length);
      for (var i = 0; i < dates.length; i++) {
        expect(dates[i].hour, 0, reason: '${dates[i]} must be midnight');
        expect(
          formatIsoDate(dates[i]),
          formatIsoDate(DateTime.utc(year, 1, i + 1)),
        );
      }
    }
  });

  test(
    'strict parser rejects trailing whitespace and malformed civil dates',
    () {
      for (final value in [
        '',
        '2026-04-16\n',
        '2026-04-16 ',
        '២០២៦-០៤-១៦',
        '2026/04/16',
        '2026-04-16Z',
      ]) {
        expect(
          () => KhmerLunar.parseDate(value),
          throwsFormatException,
          reason: value,
        );
      }
      for (final value in [
        '1900-02-29',
        '2026-13-01',
        '2026-01-00',
        '2026-01-32',
      ]) {
        expect(() => KhmerLunar.parseDate(value), throwsRangeError);
      }
    },
  );

  test('digit and text helpers preserve other text and all decimal digits', () {
    expect(toKhmerDigits('0123456789'), '០១២៣៤៥៦៧៨៩');
    expect(toLatinDigits('០១២៣៤៥៦៧៨៩'), '0123456789');
    expect(
      toLatinDigits(toKhmerDigits('ខ្មែរ 🌙 -2027.48')),
      'ខ្មែរ 🌙 -2027.48',
    );
    expect(normalizeKhmerText('  ខែ\u200Bមេសា\u00A0  ២០២៧\n'), 'ខែមេសា ២០២៧');
    expect(
      normalizeDate(DateTime.utc(2027, 4, 14, 16, 48)),
      DateTime(2027, 4, 14),
    );
  });

  test(
    'all Gregorian months retain Khmer wording with either digit system',
    () {
      for (var month = 1; month <= 12; month++) {
        final date = DateTime(2027, month, 1);
        final khmer = formatKhmerGregorianDate(date);
        final latin = formatKhmerGregorianDate(
          date,
          numberingSystem: NumberingSystem.latn,
        );
        expect(toLatinDigits(khmer), latin);
        expect(
          latin,
          'ថ្ងៃទី1 ខែ${Constant.khmerSolarMonths[month]} ឆ្នាំ2027',
        );
        expect(
          toLatinDigits(formatKhmer(date)),
          formatKhmer(date, numberingSystem: NumberingSystem.latn),
        );
      }
    },
  );

  test(
    'year cache can be cleared and month results do not mutate cached years',
    () {
      final before = KhmerLunar.year(2027);
      expect(() => before.clear(), throwsUnsupportedError);
      final month = KhmerLunar.month(2027, 1);
      month[0] = month[1];
      expect(before.first.isoDate, '2027-01-01');
      KhmerLunar.clearYearCache();
      final after = KhmerLunar.year(2027);
      expect(identical(before, after), isFalse);
      expect(after.map((d) => d.isoDate), before.map((d) => d.isoDate));
      for (final invalidMonth in [0, 13, -1]) {
        expect(() => KhmerLunar.month(2027, invalidMonth), throwsRangeError);
      }
    },
  );
}
