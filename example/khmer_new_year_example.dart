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
