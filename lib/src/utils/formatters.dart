import '../api/options.dart';
import '../api/chhankitek.dart';
import '../engine/constant.dart';
import '../models/lunar_day.dart';
import 'date_format.dart';
import 'khmer_digits.dart';

String formatLunarDate(
  LunarDay day, {
  KhmerLunarOptions options = const KhmerLunarOptions(),
}) {
  final dateText = formatIsoDate(day.date);
  final beText = options.useKhmerDigits
      ? toKhmerDigits(day.beYear)
      : day.beYear.toString();
  return '$dateText ${day.khmerMonth} BE $beText';
}

/// Full Khmer lunar text, with Khmer digits by default.
String formatKhmer(
  DateTime date, {
  NumberingSystem numberingSystem = NumberingSystem.khmr,
}) {
  final text = Chhankitek.toKhmerLunarDateFormat(date).toString();
  return numberingSystem == NumberingSystem.latn ? toLatinDigits(text) : text;
}

String formatKhmerGregorianDate(
  DateTime date, {
  NumberingSystem numberingSystem = NumberingSystem.khmr,
}) {
  final khmerMonth = Constant.khmerSolarMonths[date.month];
  final text = 'ថ្ងៃទី${date.day} ខែ$khmerMonth ឆ្នាំ${date.year}';
  return numberingSystem == NumberingSystem.khmr ? toKhmerDigits(text) : text;
}
