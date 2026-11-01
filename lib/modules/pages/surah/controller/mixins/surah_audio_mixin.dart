part of '../surah_cubit.dart';

/// Recitation of the surah. An ayah's own button loads and plays that ayah
/// alone; the "play the whole surah" button loads the playlist of every ayah.
///
/// The player is created on first use (just_audio_background allows a single
/// player instance, so an unused reader should not hold one).
mixin SurahAudioMixin on SafeCubit<SurahState> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  List<Uri> _uris = const [];
  List<MediaItem> _tags = const [];

  /// What the player holds: null = nothing, -1 = the whole surah, otherwise
  /// the index of the single ayah.
  int? _loaded;

  AudioPlayer get _audio {
    final existing = _player;
    if (existing != null) return existing;
    final p = AudioPlayer();
    _stateSub = p.playerStateStream.listen(_onPlayerState);
    return _player = p;
  }

  /// Remembers the ayahs' audio (no network until playback starts).
  Future<void> prepareAudio(List<QuranModel> ayahs, String surahName) async {
    final artUri = await AppAssets.getArtUri();
    _loaded = null;
    _uris = [
      for (final a in ayahs)
        Uri.parse(a.audioFile.isEmpty ? a.audio : a.audioFile),
    ];
    _tags = [
      for (var i = 0; i < ayahs.length; i++)
        MediaItem(
          id: '$surahName-${i + 1}',
          title: '$surahName - ${i + 1}',
          artUri: artUri,
        ),
    ];
  }

  AudioSource _source(int i) => AudioSource.uri(_uris[i], tag: _tags[i]);

  void _onPlayerState(PlayerState s) {
    if (isClosed) return;
    if (s.processingState == ProcessingState.completed) {
      _player?.pause();
      _player?.seek(Duration.zero, index: 0);
      emit(state.copyWith(isPlaying: false, playingAyah: -1));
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

  /// Loads the whole surah ([target] -1) or one ayah, unless already loaded.
  Future<bool> _load(int target) async {
    if (_uris.isEmpty) return false;
    if (_loaded == target) return true;
    try {
      // Only one player may exist: stop the full-surah recitation first.
      if (_player == null) await sl<AudioPlayerCubit>().release();
      if (target < 0) {
        await _audio.setAudioSources([
          for (var i = 0; i < _uris.length; i++) _source(i),
        ]);
      } else {
        await _audio.setAudioSource(_source(target));
      }
      _loaded = target;
      return true;
    } catch (e) {
      _loaded = null;
      _audioError(e);
      return false;
    }
  }

  /// Plays the ayah at [index] (0-based) on its own, then stops. Pressing
  /// its button again while it plays pauses it.
  Future<void> playAyah(int index) async {
    if (state.isPlaying && state.playingAyah == index) {
      _player?.pause();
      return;
    }
    if (!await _load(index)) return;
    try {
      await _audio.seek(Duration.zero);
      emit(state.copyWith(playingAyah: index));
      _audio.play();
    } catch (e) {
      _audioError(e);
    }
  }

  /// Plays the whole surah: resumes it when paused, otherwise starts it from
  /// the first ayah.
  Future<void> playFullAudio() async {
    final resume = _loaded == -1;
    if (!await _load(-1)) return;
    try {
      if (!resume) await _audio.seek(Duration.zero, index: 0);
      emit(state.copyWith(playingAyah: -1));
      _audio.play();
    } catch (e) {
      _audioError(e);
    }
  }

  void pauseFullAudio() => _player?.pause();

  void togglePlayback() =>
      state.isPlayingSurah ? pauseFullAudio() : playFullAudio();

  Future<void> disposeAudio() async {
    await _stateSub?.cancel();
    try {
      await _player?.dispose();
    } catch (e) {
      debugPrint(e.toString());
    }
    _player = null;
    _loaded = null;
  }
}
