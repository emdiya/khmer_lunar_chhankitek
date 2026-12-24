/// Civil dates of the traditional Khmer New Year celebration.
/// Dates use UTC midnight as a timezone-independent civil-date container.
class KhmerNewYearDates {
  KhmerNewYearDates({
    required this.mohaSankranta,
    required List<DateTime> veareakVanabat,
    required this.veareakLaeungSak,
  }) : veareakVanabat = List.unmodifiable(veareakVanabat);

  final DateTime mohaSankranta;

  /// One date in a three-day celebration; two in a four-day celebration.
  final List<DateTime> veareakVanabat;
  final DateTime veareakLaeungSak;
}
