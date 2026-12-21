import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';

/// Where reading stopped, per way of reading the Quran.
enum ReadingMode {
  /// "تعلّم القرآن": ayah cards of one surah.
  learn('تعلّم القرآن'),

  /// The tafsir reader.
  tafsir('التفسير');

  const ReadingMode(this.label);
  final String label;
}

/// One saved spot: surah and ayah (1-based), its mushaf page, and for the
/// tafsir the book.
class ReadingSpot {
  const ReadingSpot({
    required this.surah,
    required this.ayah,
    this.page = 0,
    this.bookId = 0,
  });

  final int surah;
  final int ayah;

  /// Mushaf page of [ayah], 0 when unknown.
  final int page;
  final int bookId;

  Map<String, Object> toJson() => {
    's': surah,
    'a': ayah,
    'p': page,
    'b': bookId,
  };

  static ReadingSpot? fromJson(Object? j) {
    if (j is! Map) return null;
    final s = j['s'], a = j['a'];
    if (s is! int || a is! int) return null;
    return ReadingSpot(
      surah: s,
      ayah: a,
      page: j['p'] is int ? j['p'] as int : 0,
      bookId: j['b'] is int ? j['b'] as int : 0,
    );
  }
}

/// The last spot of each [ReadingMode], and the last ayah read in each
/// surah so reopening a surah continues there. One JSON value in prefs.
class ReadingPositions {
  ReadingPositions._();

  /// Bumped on every save (the home card listens).
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static Map<String, dynamic> _read() {
    try {
      final raw = PreferenceUtils.getString(StorageKey.readingPositions);
      if (raw.isEmpty) return {};
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  /// The last spot read in [mode].
  static ReadingSpot? last(ReadingMode mode) =>
      ReadingSpot.fromJson(_read()[mode.name]);

  /// The last ayah read in [surah] in [mode] (1 when never opened).
  static int ayahIn(ReadingMode mode, int surah) {
    final m = _read()['${mode.name}_surahs'];
    final a = m is Map ? m['$surah'] : null;
    return a is int && a > 0 ? a : 1;
  }

  static Future<void> save(ReadingMode mode, ReadingSpot spot) async {
    final data = _read();
    final prev = ReadingSpot.fromJson(data[mode.name]);
    if (prev != null &&
        prev.surah == spot.surah &&
        prev.ayah == spot.ayah &&
        prev.page == spot.page &&
        prev.bookId == spot.bookId) {
      return;
    }
    data[mode.name] = spot.toJson();
    final surahs = Map<String, dynamic>.from(
      (data['${mode.name}_surahs'] as Map?) ?? const {},
    );
    surahs['${spot.surah}'] = spot.ayah;
    data['${mode.name}_surahs'] = surahs;
    await PreferenceUtils.setString(
      StorageKey.readingPositions,
      jsonEncode(data),
    );
    revision.value++;
  }
}
