import '../engine/traditional_calendar.dart';
import '../models/khmer_new_year_dates.dart';
import '../engine/chhankitek_engine.dart';
import '../engine/epoch.dart';
import '../models/lunar_day.dart';
import 'options.dart';

class KhmerLunar {
  static const ChhankitekEngine _engine = ChhankitekEngine();
  static final Map<int, List<LunarDay>> _yearCache = <int, List<LunarDay>>{};

  static int get minSupportedYear => kMinSupportedYear;
  static int get maxSupportedYear => kMaxSupportedYear;

  /// Parses an exact Gregorian YYYY-MM-DD civil date as UTC midnight.
  /// Rejects timestamps, normalized overflow dates, and unsupported years.
  static DateTime parseDate(String value) {
    if (!RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(value)) {
      throw FormatException('Expected YYYY-MM-DD', value);
    }
    final year = int.parse(value.substring(0, 4));
    final month = int.parse(value.substring(5, 7));
    final day = int.parse(value.substring(8, 10));
    if (year < minSupportedYear || year > maxSupportedYear) {
      throw RangeError.range(year, minSupportedYear, maxSupportedYear, 'year');
    }
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw RangeError('Invalid Gregorian date: $value');
    }
    return date;
  }

  /// Queries a strict Gregorian YYYY-MM-DD string.
  static LunarDay fromIsoDate(String value) => day(parseDate(value));

  static LunarDay day(
    DateTime date, {
    KhmerLunarOptions options = const KhmerLunarOptions(),
  }) {
    return _engine.day(date, options: options);
  }

  /// Returns true when the given date is an Uposatha day (ថ្ងៃសីល).
  static bool isSilDay(
    DateTime date, {
    KhmerLunarOptions options = const KhmerLunarOptions(),
  }) {
    return day(date, options: options).isUposatha;
  }

  /// Returns true on the day before a full/new moon observance.
  /// Quarter observances are excluded.
  static bool isKorDay(
    DateTime date, {
    KhmerLunarOptions options = const KhmerLunarOptions(),
  }) {
    final today = day(date, options: options);
    return today.lunarDay == 14 ||
        today.lunarDay == today.lunarMonth.lengthDays - 1;
  }

  static List<LunarDay> month(
    int yearValue,
    int month, {
    KhmerLunarOptions options = const KhmerLunarOptions(),
  }) {
    if (month < 1 || month > 12) {
      throw RangeError.range(month, 1, 12, 'month', 'Month must be 1-12.');
    }

    return KhmerLunar.year(
      yearValue,
      options: options,
    ).where((entry) => entry.date.month == month).toList(growable: false);
  }

  static List<LunarDay> year(
    int year, {
    KhmerLunarOptions options = const KhmerLunarOptions(),
  }) {
    final cached = _yearCache[year];
    if (cached != null) {
      return cached;
    }

    final computed = List<LunarDay>.unmodifiable(
      _engine.year(year, options: options),
    );
    _yearCache[year] = computed;
    return computed;
  }

  /// Returns every civil date from [start] through [end], inclusive.
  /// Time fields are ignored. Reversed ranges throw [RangeError].
  static List<LunarDay> range(DateTime start, DateTime end) {
    // Validate both endpoints, even when the range is reversed.
    final first = day(start);
    final last = day(end);
    final from = DateTime.utc(
      first.date.year,
      first.date.month,
      first.date.day,
    );
    final to = DateTime.utc(last.date.year, last.date.month, last.date.day);
    if (to.isBefore(from)) {
      throw RangeError('end must be on or after start');
    }
    return List<LunarDay>.unmodifiable(
      List.generate(
        to.difference(from).inDays + 1,
        (index) => day(from.add(Duration(days: index))),
      ),
    );
  }

  /// Traditional New Year celebration dates for a supported Gregorian year.
  /// These are civil dates, not timezone-aware instants or holiday schedules.
  static KhmerNewYearDates newYear(int year) =>
      TraditionalCalendar.newYear(year);

  static void clearYearCache() => _yearCache.clear();
}
