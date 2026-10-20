/// Converts Western digits (0-9) to Arabic-Indic digits (U+0660 - U+0669).
String convertToArabic(String input) {
  const arabicZero = 0x0660;
  final buffer = StringBuffer();
  for (final unit in input.runes) {
    if (unit >= 0x30 && unit <= 0x39) {
      buffer.writeCharCode(arabicZero + (unit - 0x30));
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}
