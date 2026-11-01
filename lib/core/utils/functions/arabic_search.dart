/// Arabic-aware text search: ignores tashkeel and tatweel and treats letter
/// variants as equal (أ إ آ ٱ → ا, ى ئ → ي, ة → ه, ؤ → و), so «الصلاة»
/// finds «الصَّلَاةِ».
class ArabicSearch {
  ArabicSearch(String query)
    : words = normalize(query)
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .toList(growable: false) {
    _patterns = [for (final w in words) _patternFor(w)];
  }

  /// Normalized words of the query; a text matches when it has all of them.
  final List<String> words;
  late final List<RegExp> _patterns;

  bool get isEmpty => words.isEmpty;

  static final RegExp _marks = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');
  static final RegExp _alef = RegExp('[أإآٱ]');

  static String normalize(String s) => s
      .replaceAll(_marks, '')
      .replaceAll(_alef, 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ئ', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .toLowerCase();

  /// [normalized] must come from [normalize].
  bool matchesNormalized(String normalized) {
    if (words.isEmpty) return false;
    for (final w in words) {
      if (!normalized.contains(w)) return false;
    }
    return true;
  }

  bool matches(String text) => matchesNormalized(normalize(text));

  /// Each query word as a pattern over the ORIGINAL text: letter variants
  /// and optional marks between letters.
  static RegExp _patternFor(String word) {
    const marks = '[ؐ-ًؚ-ٰٟۖ-ۭـ]*';
    final b = StringBuffer();
    for (final ch in word.split('')) {
      final cls = switch (ch) {
        'ا' => '[اأإآٱ]',
        'ي' => '[يىئ]',
        'ه' => '[هة]',
        'و' => '[وؤ]',
        _ => RegExp.escape(ch),
      };
      b
        ..write(cls)
        ..write(marks);
    }
    return RegExp(b.toString(), caseSensitive: false);
  }

  /// Ranges of the query words in the original [text], sorted, not overlapping.
  List<(int, int)> ranges(String text) {
    final out = <(int, int)>[];
    for (final p in _patterns) {
      for (final m in p.allMatches(text)) {
        out.add((m.start, m.end));
      }
    }
    out.sort((a, b) => a.$1.compareTo(b.$1));
    final merged = <(int, int)>[];
    for (final r in out) {
      if (merged.isNotEmpty && r.$1 <= merged.last.$2) {
        final last = merged.removeLast();
        merged.add((last.$1, r.$2 > last.$2 ? r.$2 : last.$2));
      } else {
        merged.add(r);
      }
    }
    return merged;
  }

  /// About [radius] characters each side of the first match, with «…».
  String snippet(String text, {int radius = 90}) {
    final r = ranges(text);
    if (r.isEmpty || text.length <= radius * 2) return text;
    var start = (r.first.$1 - radius).clamp(0, text.length);
    var end = (r.first.$2 + radius).clamp(0, text.length);
    // Cut at word boundaries.
    while (start > 0 && text[start] != ' ') {
      start--;
    }
    while (end < text.length && text[end] != ' ') {
      end++;
    }
    return '${start > 0 ? '… ' : ''}${text.substring(start, end).trim()}${end < text.length ? ' …' : ''}';
  }
}
