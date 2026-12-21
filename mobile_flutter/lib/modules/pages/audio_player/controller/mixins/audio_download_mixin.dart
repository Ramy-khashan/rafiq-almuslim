part of '../audio_player_cubit.dart';

/// What is needed to download one surah of the current recitation.
class AudioDownloadTarget {
  final int reciterId;
  final int moshafId;
  final String server;
  final String fileName;
  const AudioDownloadTarget(
    this.reciterId,
    this.moshafId,
    this.server,
    this.fileName,
  );
}

/// Offline copies of the reciter's surahs: plays the local file when present
/// and exposes the current surah as a download target.
///
/// Requires [server] (the moshaf's base URL).
mixin AudioDownloadMixin on SafeCubit<AudioPlayerState> {
  int? reciterId;
  int? moshafId;

  String get server;

  AudioDownloadRepository get _downloads => sl<AudioDownloadRepository>();

  /// The downloaded file for [surah], or null.
  File? localFileFor(SurahModel surah) {
    final r = reciterId, m = moshafId;
    if (r == null || m == null) return null;
    return _downloads.localFile(r, m, surah.url);
  }

  /// The current surah, when this recitation can be downloaded.
  AudioDownloadTarget? get downloadTarget {
    final r = reciterId, m = moshafId;
    if (r == null || m == null || server.isEmpty || !state.isReady) {
      return null;
    }
    return AudioDownloadTarget(r, m, server, state.surah.url);
  }
}
