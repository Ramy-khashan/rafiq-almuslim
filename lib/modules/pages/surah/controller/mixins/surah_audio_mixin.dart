part of '../surah_cubit.dart';

/// Recitation of the surah: one playlist of every ayah, started at any ayah.
///
/// The player is created on first use (just_audio_background allows a single
/// player instance, so an unused reader should not hold one).
mixin SurahAudioMixin on SafeCubit<SurahState> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  List<AudioSource> _sources = const [];
  bool _sourcesLoaded = false;

  AudioPlayer get _audio {
    final existing = _player;
    if (existing != null) return existing;
    final p = AudioPlayer();
    _stateSub = p.playerStateStream.listen(_onPlayerState);
    return _player = p;
  }

  /// Builds the playlist for [ayahs] (no network until playback starts).
  Future<void> prepareAudio(List<QuranModel> ayahs, String surahName) async {
    final artUri = await AppAssets.getArtUri();
    _sourcesLoaded = false;
    _sources = [
      for (var i = 0; i < ayahs.length; i++)
        AudioSource.uri(
          Uri.parse(
            ayahs[i].audioFile.isEmpty ? ayahs[i].audio : ayahs[i].audioFile,
          ),
          tag: MediaItem(
            id: '$surahName-${i + 1}',
            title: '$surahName - ${i + 1}',
            artUri: artUri,
          ),
        ),
    ];
  }

  void _onPlayerState(PlayerState s) {
    if (isClosed) return;
    if (s.processingState == ProcessingState.completed) {
      _player?.pause();
      _player?.seek(Duration.zero, index: 0);
      emit(state.copyWith(isPlaying: false));
      return;
    }
    if (s.playing != state.isPlaying) {
      emit(state.copyWith(isPlaying: s.playing));
    }
  }

  void _audioError(Object e) {
    debugPrint(e.toString());
    emit(state.copyWith(audioErrorStamp: state.audioErrorStamp + 1));
  }

  Future<bool> _ensureLoaded() async {
    if (_sources.isEmpty) return false;
    if (_sourcesLoaded) return true;
    try {
      // Only one player may exist: stop the full-surah recitation first.
      if (_player == null) await sl<AudioPlayerCubit>().release();
      await _audio.setAudioSources(_sources);
      _sourcesLoaded = true;
      return true;
    } catch (e) {
      _audioError(e);
      return false;
    }
  }

  /// Plays the ayah at [index] (0-based); playback continues with the next
  /// ayahs of the surah.
  Future<void> playAyah(int index) async {
    if (!await _ensureLoaded()) return;
    try {
      await _audio.seek(Duration.zero, index: index);
      _audio.play();
    } catch (e) {
      _audioError(e);
    }
  }

  Future<void> playFullAudio() async {
    if (!await _ensureLoaded()) return;
    try {
      _audio.play();
    } catch (e) {
      _audioError(e);
    }
  }

  void pauseFullAudio() => _player?.pause();

  void togglePlayback() => state.isPlaying ? pauseFullAudio() : playFullAudio();

  Future<void> disposeAudio() async {
    await _stateSub?.cancel();
    try {
      await _player?.dispose();
    } catch (e) {
      debugPrint(e.toString());
    }
    _player = null;
  }
}
