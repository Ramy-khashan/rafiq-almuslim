import '../../utils/constant/app_string.dart';
import '../../utils/functions/convert_to_arabic.dart';

enum ShareKind {
  ayah('آية قرآنية'),
  ayahs('آيات قرآنية'),
  hadith('حديث شريف'),
  zikr('ذِكر'),
  tafsir('تفسير');

  const ShareKind(this.label);

  /// Badge shown at the top of the share card.
  final String label;
}

/// One ayah / hadith / zikr to share as an image or text.
class ShareContent {
  const ShareContent({
    required this.kind,
    required this.text,
    required this.source,
  });

  factory ShareContent.ayah({
    required String text,
    required String surahName,
    required int ayahNumber,
  }) => ShareContent(
    kind: ShareKind.ayah,
    text: text.trim(),
    source:
        '${_withPrefix('سورة', surahName)} • الآية ${convertToArabic('$ayahNumber')}',
  );

  /// Several ayahs (e.g. selected on a mushaf page), in mushaf order. Each
  /// ayah is followed by its number; the source lists the ranges per surah,
  /// e.g. "سورة البقرة • الآيات ٢٥ - ٢٧".
  factory ShareContent.ayahs(List<SharedAyah> ayahs) {
    if (ayahs.length == 1) {
      final a = ayahs.single;
      return ShareContent.ayah(
        text: a.text,
        surahName: a.surahName,
        ayahNumber: a.ayah,
      );
    }
    final text = ayahs
        .map((a) => '${a.text.trim()} ﴿${convertToArabic('${a.ayah}')}﴾')
        .join(' ');
    final bySurah = <String, List<int>>{};
    for (final a in ayahs) {
      bySurah.putIfAbsent(a.surahName, () => []).add(a.ayah);
    }
    final source = bySurah.entries
        .map((e) {
          final label = e.value.length == 1 ? 'الآية' : 'الآيات';
          return '${_withPrefix('سورة', e.key)} • $label ${_ranges(e.value)}';
        })
        .join('\n');
    return ShareContent(kind: ShareKind.ayahs, text: text, source: source);
  }

  factory ShareContent.hadith({
    required String text,
    required String bookName,
    int? number,
  }) => ShareContent(
    kind: ShareKind.hadith,
    text: text.trim(),
    source: number == null ? bookName : bookName,
  );

  factory ShareContent.zikr({required String text, required String category}) =>
      ShareContent(kind: ShareKind.zikr, text: text.trim(), source: category);

  final ShareKind kind;
  final String text;

  /// Surah + ayah number, hadith book + number, or azkar category.
  final String source;

  /// Plain-text version for "share as text".
  String toPlainText(String link) {
    final body = kind == ShareKind.ayah ? '﴿ $text ﴾' : text;
    return [
      body,
      '',
      // Azkar are shared as the zikr alone.
      if (kind != ShareKind.zikr) ...['📖 $source', ''],
      'عبر تطبيق ${AppString.appTitle}',
      link,
    ].join('\n');
  }

  /// "٢٥ - ٢٧ و ٣٠" from sorted ayah numbers.
  static String _ranges(List<int> numbers) {
    final parts = <String>[];
    var start = numbers.first, prev = start;
    void close() => parts.add(
      start == prev
          ? convertToArabic('$start')
          : '${convertToArabic('$start')} - ${convertToArabic('$prev')}',
    );
    for (final n in numbers.skip(1)) {
      if (n == prev + 1) {
        prev = n;
        continue;
      }
      close();
      start = prev = n;
    }
    close();
    return parts.join(' و ');
  }

  static String _withPrefix(String prefix, String name) =>
      name.startsWith(prefix) ? name : '$prefix $name';
}

/// One ayah of a multi-ayah share.
class SharedAyah {
  const SharedAyah({
    required this.surahName,
    required this.ayah,
    required this.text,
  });

  final String surahName;
  final int ayah;
  final String text;
}
