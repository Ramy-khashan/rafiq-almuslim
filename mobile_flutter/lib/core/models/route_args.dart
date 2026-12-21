import '../../modules/pages/hifz/model/hifz_models.dart';
import 'audio_models.dart';
import 'quran_models.dart';

/// Typed `extra` payloads for the routes in `config/routing/app_router.dart`.

/// Mushaf (page images) reader.
class MushafReaderArgs {
  final List<FullQuranModel> surahs;
  final int index;

  /// Absolute mushaf page (1-604) to open; defaults to the surah's first page.
  final int? initialPage;

  /// Pages to read across surahs (the wird or a juz) instead of the surah's
  /// own pages.
  final (int, int)? pageRange;

  /// Shows the "أتممت الورد" bar; the screen pops `true` once confirmed.
  final bool wird;

  const MushafReaderArgs({
    required this.surahs,
    required this.index,
    this.initialPage,
    this.pageRange,
    this.wird = false,
  });

  /// Pages [first]..[last], starting at [first]; [wird] adds the done bar.
  factory MushafReaderArgs.range(
    List<FullQuranModel> surahs,
    int first,
    int last, {
    bool wird = false,
  }) {
    final at = MushafReaderArgs.atPage(surahs, first);
    return MushafReaderArgs(
      surahs: surahs,
      index: at.index,
      initialPage: first,
      pageRange: (first, last),
      wird: wird,
    );
  }

  /// Opens at [page], picking the surah that starts on / contains it.
  factory MushafReaderArgs.atPage(List<FullQuranModel> surahs, int page) {
    var i = surahs.lastIndexWhere((s) => (s.pages.first as int) <= page);
    if (i < 0) i = 0;
    return MushafReaderArgs(surahs: surahs, index: i, initialPage: page);
  }
}

/// Text surah reader (with translation / tafseer / per-ayah audio).
class SurahArgs {
  final List<QuranSurahModel> surahs;
  final int index;

  /// 1-based ayah to open at; null continues where reading stopped.
  final int? initialAyah;

  const SurahArgs({
    required this.surahs,
    required this.index,
    this.initialAyah,
  });
}

/// Surah list of one reciter's moshaf.
class ReciterSurahsArgs {
  final QuranAudioModel reciter;
  final int moshafIndex;

  const ReciterSurahsArgs({required this.reciter, required this.moshafIndex});
}

/// Full-surah audio player.
class AudioPlayerArgs {
  final int index;
  final String serverLink;
  final List<SurahModel> surahs;
  final int? reciterId;
  final int? moshafId;
  final String? reciterName;

  const AudioPlayerArgs({
    required this.index,
    required this.serverLink,
    required this.surahs,
    this.reciterId,
    this.moshafId,
    this.reciterName,
  });
}

class AzkarDetailsArgs {
  final int id;
  final String title;

  const AzkarDetailsArgs({required this.id, required this.title});
}

class HadithDetailsArgs {
  final String name;
  final String slug;

  const HadithDetailsArgs({required this.name, required this.slug});
}

/// Memorization player for an ayah range of one surah.
class HifzArgs {
  /// 1-based.
  final int surahNumber;
  final String surahName;

  /// Every ayah of the surah, for showing the one being recited.
  final List<QuranModel> ayahs;
  final HifzSettings settings;

  const HifzArgs({
    required this.surahNumber,
    required this.surahName,
    required this.ayahs,
    required this.settings,
  });
}

/// One surah with the ayahs' tafsir from [bookId].
class TafsirReaderArgs {
  /// 1-based.
  final int surahNumber;
  final String surahName;
  final int bookId;

  /// 1-based ayah to open at; null continues where reading stopped.
  final int? initialAyah;

  const TafsirReaderArgs({
    required this.surahNumber,
    required this.surahName,
    required this.bookId,
    this.initialAyah,
  });
}
