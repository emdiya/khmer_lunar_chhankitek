import 'dart:convert';

import 'package:khmer_lunar_chhankitek/khmer_lunar_chhankitek.dart';

void main() {
  // Inclusive civil-date range for a calendar or report.
  final days = KhmerLunar.range(DateTime(2026, 4, 15), DateTime(2026, 4, 17));
  print('Range: ${days.map((day) => day.isoDate).join(', ')}');
  print(
    'Sil days: ${days.where((day) => day.isUposatha).map((day) => day.isoDate).join(', ')}',
  );

  // Count from 1 within the waxing or waning phase.
  for (final day in days) {
    print(
      '${day.isoDate}: ${day.phase.name} day ${day.phaseDay} '
      '(lunarDay ${day.lunarDay})',
    );
  }

  // The encoder uses toJson automatically, including the nested lunar month.
  final day = KhmerLunar.fromIsoDate('2026-04-16');
  const encoder = JsonEncoder.withIndent('  ');
  print('\nDay JSON:');
  print(encoder.convert(day));
  print('\nMonth JSON:');
  print(encoder.convert(day.lunarMonth));
}
