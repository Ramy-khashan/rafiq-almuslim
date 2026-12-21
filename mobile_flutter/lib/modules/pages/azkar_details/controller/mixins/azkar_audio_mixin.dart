part of '../azkar_details_cubit.dart';

/// Plays a zikr's recording. The player is created on first use.
mixin AzkarAudioMixin on SafeCubit<AzkarDetailsState> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;

  AudioPlayer get _audio {
    final existing = _player;
    if (existing != null) return existing;
    final p = AudioPlayer();
    _stateSub = p.playerStateStream.listen(_onPlayerState);
    return _player = p;
  }

  void _onPlayerState(PlayerState s) {
    if (isClosed) return;
    if (s.processingState == ProcessingState.completed &&
        state.playingIndex != -1) {
      _player?.stop();
      emit(state.copyWith(playingIndex: -1));
    }
  }

  void _fail() => emit(
    state.copyWith(
      playingIndex: -1,
      audioErrorStamp: state.audioErrorStamp + 1,
    ),
  );

  Future<void> play(int index) async {
    final url = state.azkar[index].aUDIO;
    if (url == null || url.trim().isEmpty) {
      _fail();
      return;
    }
    emit(state.copyWith(playingIndex: index));
    try {
      // Only one player may exist: stop the full-surah recitation first.
      if (_player == null) await sl<AudioPlayerCubit>().release();
      final player = _audio;
      if (player.playing) await player.stop();
      // A downloaded recording plays offline.
      final local = sl<AzkarAudioRepository>().fileFor(state.azkar[index].iD);
      await player.setAudioSource(
        AudioSource.uri(
          local?.uri ?? Uri.parse(url.trim()),
          tag: MediaItem(
            id: 'azkar-$index-${url.hashCode}',
            title: 'الأذكار',
            artUri: await AppAssets.getArtUri(),
          ),
        ),
      );
      await player.play();
    } catch (e) {
      debugPrint(e.toString());
      _fail();
    }
  }

  void stop() {
    _player?.stop();
    emit(state.copyWith(playingIndex: -1));
  }

  void togglePlay(int index) =>
      state.playingIndex == index ? stop() : play(index);

  Future<void> disposeAudio() async {
    await _stateSub?.cancel();
    await _player?.dispose();
    _player = null;
  }
}
