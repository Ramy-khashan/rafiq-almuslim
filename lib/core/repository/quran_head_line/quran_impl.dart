import 'package:flutter/foundation.dart';

import '../../connection/concept/end_points.dart';
import '../../connection/interfaces/api_consumer.dart';
import '../../models/quran_models.dart';

/// Fetches the whole Quran text pack: three requests (one per edition)
/// instead of thousands of per-ayah calls.
///
/// * `quran-uthmani` -> Arabic text
/// * `en.sahih`      -> English translation
/// * `ar.muyassar`   -> Arabic tafseer (Al-Muyassar)
///
/// Recitation URLs are computed from the global ayah number, no request.
class QuranImpl {
  final ApiConsumer dio;
  QuranImpl({required this.dio});

  /// [onStep] is called with the number of editions fetched so far (1..3).
  /// Returns a map from surah number (1-based) to its ayahs.
  Future<Map<int, List<QuranModel>>> fetchWholeQuran({
    void Function(int step)? onStep,
  }) async {
    final ar = await _edition(EndPoints.editionArabic);
    onStep?.call(1);
    final en = await _edition(EndPoints.editionEnglish);
    onStep?.call(2);
    final tafseer = await _edition(EndPoints.editionTafseer);
    onStep?.call(3);

    if (ar.length != en.length || ar.length != tafseer.length) {
      throw const FormatException('Quran editions have different surah counts');
    }

    final result = <int, List<QuranModel>>{};
    for (var s = 0; s < ar.length; s++) {
      final aAr = _ayahs(ar[s]);
      final aEn = _ayahs(en[s]);
      final aTf = _ayahs(tafseer[s]);
      if (aAr.length != aEn.length || aAr.length != aTf.length) {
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
            tafser: _clean(aTf[i]['text']),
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
