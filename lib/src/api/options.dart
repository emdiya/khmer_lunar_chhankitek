class KhmerLunarOptions {
  const KhmerLunarOptions({this.useKhmerDigits = false, this.locale = 'km'});

  final bool useKhmerDigits;

  /// Reserved for future localization. Current formatter wording is Khmer.
  final String locale;
}
