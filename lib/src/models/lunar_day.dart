import 'lunar_month.dart';
import 'lunar_phase.dart';
import '../utils/date_format.dart';
import '../utils/formatters.dart';

class LunarDay {
  const LunarDay({
    required this.date,
    required this.lunarDay,
    required this.phase,
    required this.lunarMonth,
    required this.isUposatha,
    required this.isFullMoon,
    required this.isNewMoon,
    required this.beYear,
  });

  final DateTime date;
  final int lunarDay;
  final LunarPhase phase;
  final LunarMonth lunarMonth;
  final bool isUposatha;
  final bool isFullMoon;
  final bool isNewMoon;
  final int beYear;

  String get khmerMonth => lunarMonth.name;

  String get isoDate => formatIsoDate(date);

  bool get isKorDay => lunarDay == 14 || lunarDay == lunarMonth.lengthDays - 1;

  String get formatted => formatKhmer(date);

  /// Day within the waxing or waning phase, starting at 1.
  int get phaseDay => phase == LunarPhase.waxing ? lunarDay : lunarDay - 15;

  /// A fresh JSON-compatible map. The date is a civil YYYY-MM-DD string.
  Map<String, Object> toJson() => {
    'date': isoDate,
    'lunarDay': lunarDay,
    'phase': phase.name,
    'phaseDay': phaseDay,
    'lunarMonth': lunarMonth.toJson(),
    'khmerMonth': khmerMonth,
    'isUposatha': isUposatha,
    'isFullMoon': isFullMoon,
    'isNewMoon': isNewMoon,
    'beYear': beYear,
    'isKorDay': isKorDay,
    'formatted': formatted,
  };
}
