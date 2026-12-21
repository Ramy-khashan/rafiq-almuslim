const _counts = {
  'مرتين': 2,
  'ثلاث': 3,
  'أربع': 4,
  'خمس': 5,
  'سبع': 7,
  'عشر': 10,
  'مائة': 100,
  'مئة': 100,
};

final _tashkeel = RegExp('[ً-ْـ]');
final _countAfterQuote = RegExp('(${_counts.keys.join('|')})\\s*(مرات|مرة)');

/// How many times a zikr is said. The source (Hisn al-Muslim) sometimes
/// leaves REPEAT at 1 while the text, after the closing `))` of the zikr,
/// says e.g. "(سبع مرات)"; the stated count wins then. A count inside the
/// quote (a hadith that mentions "مائة مرة") is not an instruction.
int zikrRepeat(int? repeat, String? text) {
  final r = (repeat ?? 1) < 1 ? 1 : (repeat ?? 1);
  if (r > 1 || text == null) return r;
  final plain = text.replaceAll(_tashkeel, '');
  final end = plain.lastIndexOf('))');
  if (end < 0) return r;
  final m = _countAfterQuote.firstMatch(plain.substring(end + 2));
  return m == null ? r : _counts[m.group(1)]!;
}
