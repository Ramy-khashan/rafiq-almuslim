import 'audio_models.dart';
import 'quran_models.dart';

/// Typed `extra` payloads for the routes in `config/routing/app_router.dart`.

/// Mushaf (page images) reader.
class MushafReaderArgs {
  final List<FullQuranModel> surahs;
  final int index;

  /// Absolute mushaf page (1-604) to open; defaults to the surah's first page.
  final int? initialPage;

  const MushafReaderArgs({
    required this.surahs,
    required this.index,
    this.initialPage,
  });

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

  const SurahArgs({required this.surahs, required this.index});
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
