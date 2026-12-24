# Khmer Lunar Chhankitek

![Khmer Lunar Chhankitek](https://raw.githubusercontent.com/emdiya/khmer_lunar_chhankitek/main/assets/khmer-lunar-chhankitek-banner.svg)

Khmer lunar date calculation, Khmer New Year helpers, and Khmer date formatting in pure Dart.

## Features

- Khmer lunar engine with day, month, and year APIs
- Khmer formatted lunar date via `Chhankitek.toKhmerLunarDateFormat(...)`
- Buddhist observance helpers: `KhmerLunar.isSilDay(...)`, `KhmerLunar.isKorDay(...)`
- Khmer New Year calculation via `KhmerNewYearCal`
- Khmer formatting helpers, including Gregorian date in Khmer style
- Pure Dart (works in Flutter, CLI, and server-side Dart)

## API Overview

- `KhmerLunar`
  - `day(DateTime)`
  - `month(int year, int month)`
  - `year(int year)`
  - `isSilDay(DateTime)`
  - `isKorDay(DateTime)`
- `Chhankitek`
  - `toKhmerLunarDateFormat(DateTime)`
- `KhmerNewYearCal`
  - `KhmerNewYearCal(jsYear).khmerNewYear`
- Formatting utilities
  - `toKhmerDigits(...)`
  - `formatKhmerGregorianDate(DateTime)`
  - `formatIsoDate(...)`, `formatIsoDateTime(...)`

## Installation

### New in 1.0.3

Version 1.0.3 adds flexible queries and exports alongside strict civil-date
parsing and Khmer formatting:

- `KhmerLunar.range(start, end)` for inclusive custom date ranges.
- `LunarDay.toJson()` and `LunarMonth.toJson()` for JSON export.
- `LunarDay.phaseDay` for the day within the waxing or waning phase.

See [the runnable demo and its expected output](#demo-ranges-json-export-and-phase-days)
for range queries, phase days, and pretty-printed JSON.

Additional date and formatting APIs:

```dart
final result = KhmerLunar.fromIsoDate('2026-04-16');
print(result.isoDate); // 2026-04-16
print(result.formatted); // Full Khmer lunar date, with Khmer digits
print(result.isKorDay); // false
print(formatKhmer(result.date, numberingSystem: NumberingSystem.latn));
print(formatKhmerGregorianDate(result.date,
    numberingSystem: NumberingSystem.latn)); // ថ្ងៃទី16 ខែមេសា ឆ្នាំ2026
print(toLatinDigits('២០២៦')); // 2026
```

`KhmerLunar.parseDate` returns UTC midnight for a strict `YYYY-MM-DD` civil
date. Malformed strings throw `FormatException`; invalid dates and dates outside
1900–2100 throw `RangeError`. Timestamp strings are rejected. Existing `DateTime`
APIs use the supplied year, month, and day without timezone conversion. Convert
instants to the intended timezone before querying. Named IANA timezone conversion
is not included. `NumberingSystem` changes only digits; wording remains Khmer.
`KhmerLunarOptions.locale` is reserved and does not currently translate output.

### Published package

```yaml
dependencies:
  khmer_lunar_chhankitek: ^1.0.3
```

Dart types are included in the package; no separate types package is needed.

## Quick Start

```dart
import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';

void main() {
  final date = DateTime(2026, 4, 16);
  final day = KhmerLunar.day(date);
  final monthDays = KhmerLunar.month(date.year, date.month);
  final khmerDate = Chhankitek.toKhmerLunarDateFormat(date);

  print(khmerDate.toString());
  print(formatKhmerGregorianDate(date));
  print('Uposatha: ${day.isUposatha}');
  print('Days this month: ${monthDays.length}');

  final isSil = KhmerLunar.isSilDay(date);
  final isKor = KhmerLunar.isKorDay(date);
  print('ថ្ងៃសីល: $isSil');
  print('ថ្ងៃកោរ: $isKor');
  print(
    '${formatKhmerGregorianDate(date)} ជា'
    '${isSil ? 'ថ្ងៃសីល' : (isKor ? 'ថ្ងៃកោរ' : 'ថ្ងៃធម្មតា')}',
  );
}
```

Example output:

```text
ថ្ងៃព្រហស្បតិ៍ ១៤រោច ខែចេត្រ ឆ្នាំមមី អដ្ឋស័ក ព.ស.២៥៦៩
ថ្ងៃទី១៦ ខែមេសា ឆ្នាំ២០២៦
Uposatha: true
Days this month: 30
ថ្ងៃសីល: true
ថ្ងៃកោរ: false
ថ្ងៃទី១៦ ខែមេសា ឆ្នាំ២០២៦ ជាថ្ងៃសីល
```

## Khmer Formatted Lunar Date

```dart
import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';

void main() {
  print(formatKhmer(KhmerLunar.parseDate('2026-01-03')));
}
```

Example output:

```text
ថ្ងៃសៅរ៍ ១៥កើត ពេញបូណ៌មី ខែបុស្ស ឆ្នាំម្សាញ់ សប្ដស័ក ព.ស.២៥៦៩
```

## Lunar Day Result

`KhmerLunar.fromIsoDate('2026-04-16')` returns a typed `LunarDay`.
Call `result.toJson()` for a JSON-compatible map, or use `jsonEncode(result)`
from `dart:convert`:

```json
{
  "date": "2026-04-16",
  "lunarDay": 29,
  "phase": "waning",
  "phaseDay": 14,
  "lunarMonth": {
    "index": 5,
    "name": "ចេត្រ",
    "isLeapMonth": false,
    "lengthDays": 29
  },
  "khmerMonth": "ចេត្រ",
  "isUposatha": true,
  "isFullMoon": false,
  "isNewMoon": true,
  "beYear": 2569,
  "isKorDay": false,
  "formatted": "ថ្ងៃព្រហស្បតិ៍ ១៤រោច ខែចេត្រ ឆ្នាំមមី អដ្ឋស័ក ព.ស.២៥៦៩"
}
```

`date` is a local-midnight `DateTime`; `isoDate` is its civil-date string.
`phase` is a `LunarPhase` enum.

## Month and Year Queries

```dart
final april = KhmerLunar.month(2026, 4);
final silDays = april.where((entry) => entry.isUposatha);
final calendar = KhmerLunar.year(2026);

print(april.length); // 30
print(calendar.length); // 365
print(silDays.map((entry) => entry.isoDate).toList());
```

## Custom Date Ranges and Export

```dart
final days = KhmerLunar.range(
  DateTime(2026, 4, 1),
  DateTime(2026, 5, 10),
);
final observances = days.where((day) => day.isUposatha);
final records = observances.map((day) => day.toJson()).toList();
print(records);
```

Ranges include both endpoints, ignore time fields, and return an unmodifiable
list. Reversed ranges throw `RangeError`; unsupported endpoints throw
`InvalidYearRangeException`. Use ranges for calendar grids, reports, or
observance lists spanning multiple months.

`phaseDay` counts from 1 within each phase: lunar day 29 is waning day 14.
`toJson()` returns fresh nested maps with a civil-date string and enum name;
editing those maps does not change calendar results. Formatting in JSON uses
Khmer digits by default.

## Khmer New Year Calculation

`KhmerNewYearCal` expects a traditional `jsYear`, rather than a Gregorian
year. Keep the conversion explicit and display the returned hour and minute
as `HH:mm`:

```dart
import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';

void main() {
  const gregorianYear = 2027;
  // The constructor expects the traditional jsYear, not a Gregorian year.
  const jsYear = (gregorianYear + 544) - 1182;
  final newYear = KhmerNewYearCal(jsYear).khmerNewYear;
  final time = newYear.timeOfNewYear;
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');

  print('ការគណនាចូលឆ្នាំខ្មែរ សម្រាប់ឆ្នាំគ្រិស្តសករាជ៖ $gregorianYear');
  print('ឆ្នាំចុល្លសករាជ (jsYear)៖ $jsYear');
  print('ម៉ោងចូលឆ្នាំ៖ $hour:$minute');
  print('តម្លៃគណនាថ្ងៃឡើងស័ក (dayLerngSak)៖ ${newYear.dayLerngSak}');

  final dates = KhmerLunar.newYear(gregorianYear);
  var dayNumber = 0;
  void printCelebration(DateTime date, String name, String description) {
    dayNumber++;
    print(
      '\nថ្ងៃទី ${toKhmerDigits(dayNumber)} — $name៖ '
      '${formatKhmerGregorianDate(date)}',
    );
    print('  $description');
  }

  printCelebration(
    dates.mohaSankranta,
    'វារៈមហាសង្ក្រាន្ត (Moha Sankranta)',
    'ទទួលទេវតាឆ្នាំថ្មី ទៅវត្តរាប់បាត្រ ពូនភ្នំខ្សាច់ ស្តាប់ធម៌ទេសនា។',
  );
  for (final date in dates.veareakVanabat) {
    printCelebration(
      date,
      'វារៈវ័នបត (Veareak Vanabat)',
      'ជូនសម្លៀកបំពាក់ នំចំណី លុយកាក់ដល់អ្នកមានគុណ '
          'ធ្វើទាន និងពូនភ្នំខ្សាច់/បង្សុកូល។',
    );
  }
  printCelebration(
    dates.veareakLaeungSak,
    'វារៈឡើងស័ក (Veareak Laeung Sak)',
    'ឆ្លងភ្នំខ្សាច់ ស្រង់ទឹកព្រះសង្ឃ និងព្រះពុទ្ធរូប រួមទាំងលេងល្បែង។',
  );
}
```

Expected output:

```text
ការគណនាចូលឆ្នាំខ្មែរ សម្រាប់ឆ្នាំគ្រិស្តសករាជ៖ 2027
ឆ្នាំចុល្លសករាជ (jsYear)៖ 1389
ម៉ោងចូលឆ្នាំ៖ 16:48
តម្លៃគណនាថ្ងៃឡើងស័ក (dayLerngSak)៖ 4

ថ្ងៃទី ១ — វារៈមហាសង្ក្រាន្ត (Moha Sankranta)៖ ថ្ងៃទី១៤ ខែមេសា ឆ្នាំ២០២៧
  ទទួលទេវតាឆ្នាំថ្មី ទៅវត្តរាប់បាត្រ ពូនភ្នំខ្សាច់ ស្តាប់ធម៌ទេសនា។

ថ្ងៃទី ២ — វារៈវ័នបត (Veareak Vanabat)៖ ថ្ងៃទី១៥ ខែមេសា ឆ្នាំ២០២៧
  ជូនសម្លៀកបំពាក់ នំចំណី លុយកាក់ដល់អ្នកមានគុណ ធ្វើទាន និងពូនភ្នំខ្សាច់/បង្សុកូល។

ថ្ងៃទី ៣ — វារៈឡើងស័ក (Veareak Laeung Sak)៖ ថ្ងៃទី១៦ ខែមេសា ឆ្នាំ២០២៧
  ឆ្លងភ្នំខ្សាច់ ស្រង់ទឹកព្រះសង្ឃ និងព្រះពុទ្ធរូប រួមទាំងលេងល្បែង។
```

Run this example:

```bash
dart run example/khmer_new_year_example.dart
```

`timeOfNewYear` contains hour and minute fields, rather than a complete
Gregorian date or timezone-aware timestamp. `dayLerngSak` is a low-level
calendar value; it is not the number of New Year holiday days.

`KhmerLunar.newYear(year)` returns the traditional celebration dates:
`mohaSankranta`, `veareakVanabat`, and `veareakLaeungSak`.
`veareakVanabat` is an unmodifiable list because a four-day celebration has
two Vanabat days (for example, April 14–15 in 2024). Dates are UTC midnight
containers for civil dates; they do not represent the time of the ceremony.
Supported years are 1900–2100; others throw `InvalidYearRangeException`.
These calculated dates are separate from government holiday schedules.

The 2027 example agrees with the
[Khmer calendar for April 16, 2027](https://khmer-calendar.com/en/2027/04/16).

### សេចក្ដីពន្យល់ជាភាសាខ្មែរ

- `KhmerLunar.newYear(2027)` ផ្ដល់កាលបរិច្ឆេទថ្ងៃមហាសង្ក្រាន្ត
  ថ្ងៃវារៈវ័នបត និងថ្ងៃវារៈឡើងស័ក។ សម្រាប់ឆ្នាំ ២០២៧ គឺថ្ងៃទី ១៤, ១៥
  និង ១៦ ខែមេសា រៀងគ្នា។
- `veareakVanabat` ជាបញ្ជីកាលបរិច្ឆេទ ព្រោះឆ្នាំដែលមានពិធីបួនថ្ងៃ
  មានថ្ងៃវារៈវ័នបតពីរថ្ងៃ។
- `gregorianYear` ជាឆ្នាំគ្រិស្តសករាជដែលចង់គណនា ឧទាហរណ៍ `2027`។
- `KhmerNewYearCal` ទទួលឆ្នាំចុល្លសករាជ (`jsYear`)។ សម្រាប់ឧទាហរណ៍នេះ
  បម្លែងតាមរូបមន្ត `(2027 + 544) - 1182` បាន `1389`។
- `timeOfNewYear.hour` និង `timeOfNewYear.minute` ជាម៉ោង និងនាទីចូលឆ្នាំ
  ដែលបានពីការគណនា។ លទ្ធផលឆ្នាំនេះគឺ `16:48` ឬ ម៉ោង ១៦ និង ៤៨ នាទី។
- `padLeft(2, '0')` បន្ថែមលេខសូន្យខាងមុខនៅពេលចាំបាច់ ដូចជា `08:05`។
- `dayLerngSak` ជាតម្លៃសម្រាប់ការគណនាថ្ងៃឡើងស័ក។ តម្លៃ `4` នេះ
  មិនមែនមានន័យថាពិធីបុណ្យចូលឆ្នាំមានរយៈពេល ៤ ថ្ងៃទេ។
- លទ្ធផលម៉ោង និងនាទីនេះមិនមែនជាកាលបរិច្ឆេទគ្រិស្តសករាជពេញលេញ
  ហើយក៏មិនមែនជា timestamp ដែលភ្ជាប់តំបន់ពេលវេលាដែរ។

## Supported Range and Calendar Conventions

- Supported dates: `1900-01-01` through `2100-12-31`, inclusive.
- Gregorian month arguments are numbered 1–12.
- `lunarDay` is 1–15 for waxing and 16–29/30 for waning.
- `lunarMonth.index` uses 1–12 for regular months and 13/14 for repeated
  Asadh months; both repeated months have `isLeapMonth: true`.
- Sil days are the 8th and 15th waxing days, the 8th waning day, and the
  last waning day. Kor days precede full/new moon observances, excluding quarters.
- Buddhist Era changes on the day after the full moon of Pisakh.

Inputs are civil dates. Convert timestamps to the intended local date before
calling the API. `parseDate` and `fromIsoDate` accept an exact `YYYY-MM-DD`
string without a time or timezone suffix. `parseDate` returns UTC midnight.
`DateTime` APIs use the supplied year, month, and day, ignoring time and the UTC
flag. Internal arithmetic uses UTC to avoid daylight-saving shifts.
Named IANA timezone conversion is not included.

Malformed strings throw `FormatException`. Invalid civil dates and unsupported
years passed to `parseDate` or `fromIsoDate` throw `RangeError`. Existing
`DateTime` and year APIs throw `InvalidYearRangeException` for unsupported years;
invalid month arguments throw `RangeError`.

```dart
KhmerLunar.fromIsoDate('2026-04-31'); // RangeError: invalid Gregorian date
KhmerLunar.fromIsoDate('2101-01-01'); // RangeError: outside supported range
KhmerLunar.fromIsoDate('2026-4-16');  // FormatException: expected YYYY-MM-DD
```

## Testing

From this source repository:

```bash
dart pub get
dart analyze
dart test
```

Tests cover known dates, Khmer formatting, digit conversion, strict civil-date
parsing, supported boundaries, Buddhist Era rollover, and civil-date behavior.
The calendar consistency test checks lunar continuity and observance consistency
across all 73,414 supported dates.

Run the exhaustive calendar checks or the new formatting and parsing examples:

```bash
dart test test/calendar_consistency_test.dart
dart test test/civil_date_formatting_test.dart
```

## Verification Examples

| Case | Input | Expected |
| --- | --- | --- |
| Gregorian leap year | `KhmerLunar.month(2000, 2).length` | `29` |
| Gregorian century exception | `KhmerLunar.month(2100, 2).length` | `28` |
| First repeated Asadh | `KhmerLunar.fromIsoDate('2026-06-15').lunarMonth.index` | `13` |
| Second repeated Asadh | `KhmerLunar.fromIsoDate('2026-07-15').lunarMonth.index` | `14` |
| Buddhist Era rollover | `KhmerLunar.fromIsoDate('2026-05-02').beYear` | `2570` |
| Invalid civil date | `KhmerLunar.fromIsoDate('2100-02-29')` | `RangeError` |

## Run the Example

```bash
dart run example/khmer_lunar_chhankitek_example.dart
```

The example prints calendar details for today and May 31, 2026.
Use the Quick Start code above for the fixed April 16 example. To query another date:

```dart
final result = KhmerLunar.fromIsoDate('2000-02-29');
print(result.formatted);
```

## Demo: Ranges, JSON Export, and Phase Days

Run from the repository root:

```bash
dart run example/flexible_queries_example.dart
```

This demo queries April 15–17, filters Sil days, displays phase-day numbers,
and exports a day and its lunar month as JSON.

Expected output:

```text
Range: 2026-04-15, 2026-04-16, 2026-04-17
Sil days: 2026-04-16
2026-04-15: waning day 13 (lunarDay 28)
2026-04-16: waning day 14 (lunarDay 29)
2026-04-17: waxing day 1 (lunarDay 1)

Day JSON:
{
  "date": "2026-04-16",
  "lunarDay": 29,
  "phase": "waning",
  "phaseDay": 14,
  "lunarMonth": {
    "index": 5,
    "name": "ចេត្រ",
    "isLeapMonth": false,
    "lengthDays": 29
  },
  "khmerMonth": "ចេត្រ",
  "isUposatha": true,
  "isFullMoon": false,
  "isNewMoon": true,
  "beYear": 2569,
  "isKorDay": false,
  "formatted": "ថ្ងៃព្រហស្បតិ៍ ១៤រោច ខែចេត្រ ឆ្នាំមមី អដ្ឋស័ក ព.ស.២៥៦៩"
}

Month JSON:
{
  "index": 5,
  "name": "ចេត្រ",
  "isLeapMonth": false,
  "lengthDays": 29
}
```

## Performance

The calendar calculates lunar months from the 1900-01-01 anchor using
traditional leap month and leap day rules. Year queries are cached in memory;
`KhmerLunar.clearYearCache()` clears that cache. Cached year lists are
unmodifiable, and result fields are final.

## Continuous Integration and Publishing

GitHub Actions checks formatting, analysis, tests, release versions, and examples.
CI covers Dart 3.11.0 and stable on Linux, plus stable on Intel macOS and Windows.
Additional Linux checks cover timezones, JavaScript compilation, and package
validation.

After the one-time pub.dev setup, pushing a version tag such as `v1.0.3`
automatically publishes the package when all CI checks pass. Publishing uses
short-lived GitHub OIDC credentials; no stored pub.dev token is needed.

See [release setup and instructions](https://github.com/emdiya/khmer_lunar_chhankitek/blob/main/.github/RELEASING.md).
