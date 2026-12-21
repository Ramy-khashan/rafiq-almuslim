import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One word of a mushaf line: its QPC V2 glyph(s) in the page font and the
/// ayah it belongs to (ayah-end markers belong to their ayah).
class MushafWord {
  const MushafWord(this.glyph, this.surah, this.ayah);

  final String glyph;
  final int surah;
  final int ayah;
}

sealed class MushafLine {
  const MushafLine();
}

/// Decorated surah title.
class SurahHeaderLine extends MushafLine {
  const SurahHeaderLine(this.surah);
  final int surah;
}

class BasmalaLine extends MushafLine {
  const BasmalaLine();
}

/// A line of ayah words, justified to the full width unless [centered].
class AyahLine extends MushafLine {
  const AyahLine(this.words, {required this.centered});
  final List<MushafWord> words;
  final bool centered;
}

/// One page of the KFGQPC V2 (1421H) Madani mushaf: 15 lines.
class MushafPageLayout {
  const MushafPageLayout({
    required this.page,
    required this.lines,
    required this.widestLineEm,
  });

  final int page;
  final List<MushafLine> lines;

  /// Natural width of the widest ayah line, in em of the page font.
  final double widestLineEm;

  /// Surah of the first ayah on the page.
  int get firstSurah => lines
      .whereType<AyahLine>()
      .map((l) => l.words.first.surah)
      .firstWhere((_) => true, orElse: () => 1);
}

/// Loads `assets/json/mushaf_pages.json` (built by
/// `tool/build_mushaf_layout.py`) once, parsing it off the UI isolate.
class MushafLayoutRepository {
  MushafLayoutRepository._();

  static const int linesPerPage = 15;

  static Future<List<MushafPageLayout>>? _pages;

  static Future<List<MushafPageLayout>> all() =>
      _pages ??= _load().catchError((Object e) {
        _pages = null; // allow a retry after a failure
        throw e;
      });

  static Future<MushafPageLayout> page(int page) async =>
      (await all())[page - 1];

  static Future<Map<int, List<int>>>? _ayahPages;

  /// Mushaf page of each ayah of [surah] (index 0 = ayah 1): the page its
  /// first word is on.
  static Future<List<int>> pagesOfSurah(int surah) async =>
      (await (_ayahPages ??= _buildAyahPages()))[surah] ?? const [];

  static Future<Map<int, List<int>>> _buildAyahPages() async {
    final out = <int, List<int>>{};
    for (final p in await all()) {
      for (final line in p.lines.whereType<AyahLine>()) {
        for (final w in line.words) {
          final list = out.putIfAbsent(w.surah, () => <int>[]);
          if (list.length < w.ayah) list.add(p.page);
        }
      }
    }
    return out;
  }

  static Future<List<MushafPageLayout>> _load() async {
    final raw = await rootBundle.loadString('assets/json/mushaf_pages.json');
    return compute(parse, raw);
  }

  @visibleForTesting
  static List<MushafPageLayout> parse(String raw) {
    final data = jsonDecode(raw) as List;
    return [
      for (var i = 0; i < data.length; i++)
        MushafPageLayout(
          page: i + 1,
          widestLineEm: (data[i]['e'] as num).toDouble(),
          lines: [for (final l in data[i]['l'] as List) _line(l as List)],
        ),
    ];
  }

  static MushafLine _line(List l) => switch (l[0]) {
    's' => SurahHeaderLine(l[1] as int),
    'b' => const BasmalaLine(),
    _ => AyahLine([
      for (final w in l[2] as List)
        MushafWord(w[0] as String, w[1] as int, w[2] as int),
    ], centered: l[1] == 1),
  };
}
