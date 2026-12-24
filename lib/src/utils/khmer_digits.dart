const List<String> _khmerDigits = <String>[
  '០',
  '១',
  '២',
  '៣',
  '៤',
  '៥',
  '៦',
  '៧',
  '៨',
  '៩',
];

/// Digit selection for Khmer date formatters. Names and wording remain Khmer.
enum NumberingSystem { khmr, latn }

/// Converts Khmer digits to Latin digits, preserving all other characters.
String toLatinDigits(Object input) {
  var text = input.toString();
  for (var digit = 0; digit < _khmerDigits.length; digit++) {
    text = text.replaceAll(_khmerDigits[digit], '$digit');
  }
  return text;
}

String toKhmerDigits(Object input) {
  final text = input.toString();
  final buffer = StringBuffer();

  for (final codePoint in text.runes) {
    final char = String.fromCharCode(codePoint);
    final digit = int.tryParse(char);
    if (digit == null) {
      buffer.write(char);
    } else {
      buffer.write(_khmerDigits[digit]);
    }
  }

  return buffer.toString();
}
