import 'package:flutter/foundation.dart';

import '../../connection/concept/end_points.dart';
import '../../connection/interfaces/api_consumer.dart';
import '../../data/tafsir_books.dart';
import '../../models/quran_models.dart';
import '../../utils/functions/tafsir_text.dart';
import '../tafsir/tafsir_repository.dart';

/// Fetches the whole Quran text pack: three requests (two editions and one
/// tafsir book) instead of thousands of per-ayah calls.
///
/// * `quran-uthmani` -> Arabic text
/// * `en.sahih`      -> English translation
/// * المنتخب (Quranpedia dump) -> the short Arabic tafsir under each ayah
///
/// Recitation URLs are computed from the global ayah number, no request.
class QuranImpl {
  final ApiConsumer dio;
  final TafsirRepository tafsir;
  QuranImpl({required this.dio, required this.tafsir});

  /// [onStep] is called with the number of parts fetched so far (1..3).
  /// Returns a map from surah number (1-based) to its ayahs.
  Future<Map<int, List<QuranModel>>> fetchWholeQuran({
    void Function(int step)? onStep,
  }) async {
    final ar = await _edition(EndPoints.editionArabic);
    onStep?.call(1);
    final en = await _edition(EndPoints.editionEnglish);
    onStep?.call(2);
    // Also fills the tafsir sheet's cache for this book.
    if (!tafsir.isDownloaded(TafsirBooks.muntakhab.id)) {
      await tafsir.downloadBook(TafsirBooks.muntakhab.id);
    }
    final tafseer = await tafsir.allOf(TafsirBooks.muntakhab.id);
    onStep?.call(3);

    if (ar.length != en.length) {
      throw const FormatException('Quran editions have different surah counts');
    }

    final result = <int, List<QuranModel>>{};
    for (var s = 0; s < ar.length; s++) {
      final aAr = _ayahs(ar[s]);
      final aEn = _ayahs(en[s]);
      if (aAr.length != aEn.length) {
        throw FormatException('Ayah count mismatch in surah ${s + 1}');
      }
      final list = <QuranModel>[];
      for (var i = 0; i < aAr.length; i++) {
        final global = (aAr[i]['number'] as num).toInt();
        list.add(
          QuranModel(
            textAr: _clean(aAr[i]['text']),
            textEn: _clean(aEn[i]['text']),
            audio: EndPoints.ayahAudio(global),
            audioFile: '',
            tafser: tafsirPlainText(tafseer['${s + 1}:${i + 1}'] ?? ''),
          ),
        );
      }
      result[s + 1] = list;
    }
    debugPrint('QuranImpl: parsed ${result.length} surahs');
    return result;
  }

  Future<List> _edition(String edition) async {
    final res = await dio.get(EndPoints.quranEdition(edition));
    final surahs = res['data']['surahs'];
    if (surahs is! List || surahs.length != 114) {
      throw FormatException('Unexpected response for $edition');
    }
    return surahs;
  }

  List<Map> _ayahs(dynamic surah) => List<Map>.from(surah['ayahs'] as List);

  String _clean(dynamic v) => (v ?? '').toString().replaceAll('﻿', '');
}
