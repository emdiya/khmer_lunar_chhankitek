import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';
import 'package:test/test.dart';

void main() {
  test('strict ISO parsing rejects normalization and timestamps', () {
    for (final value in ['1900-01-01', '2000-02-29', '2100-12-31']) {
      expect(KhmerLunar.fromIsoDate(value).isoDate, value);
      expect(KhmerLunar.parseDate(value).isUtc, isTrue);
    }
    for (final value in [
      '2026-04-31',
      '2100-02-29',
      '2026-00-01',
      '2101-01-01',
    ]) {
      expect(() => KhmerLunar.parseDate(value), throwsRangeError);
    }
    for (final value in ['2026-4-16', '2026-04-16T00:00:00Z', ' 2026-04-16']) {
      expect(() => KhmerLunar.parseDate(value), throwsFormatException);
    }
  });

  test('April example and digit selection agree', () {
    final result = KhmerLunar.fromIsoDate('2026-04-16');
    expect(
      result.formatted,
      'ថ្ងៃព្រហស្បតិ៍ ១៤រោច ខែចេត្រ ឆ្នាំមមី អដ្ឋស័ក ព.ស.២៥៦៩',
    );
    expect(
      formatKhmer(result.date, numberingSystem: NumberingSystem.latn),
      'ថ្ងៃព្រហស្បតិ៍ 14រោច ខែចេត្រ ឆ្នាំមមី អដ្ឋស័ក ព.ស.2569',
    );
    expect(formatKhmerGregorianDate(result.date), 'ថ្ងៃទី១៦ ខែមេសា ឆ្នាំ២០២៦');
    expect(
      formatKhmerGregorianDate(
        result.date,
        numberingSystem: NumberingSystem.latn,
      ),
      'ថ្ងៃទី16 ខែមេសា ឆ្នាំ2026',
    );
    expect(result.isKorDay, isFalse);
    expect(KhmerLunar.fromIsoDate('2026-04-15').isKorDay, isTrue);
    expect(
      KhmerLunar.fromIsoDate('2100-12-31').isKorDay,
      KhmerLunar.isKorDay(DateTime.utc(2100, 12, 31)),
    );
    expect(toLatinDigits('ឆ្នាំ២០២៦ / 2026'), 'ឆ្នាំ2026 / 2026');
    expect(result.formatted, contains('១៤'));
  });
}
