part of '../audio_player_cubit.dart';

/// Owns the [AudioPlayer] and its stream subscriptions.
///
/// Position / buffering / duration and the play-button state are pushed to
/// [ValueNotifier]s so only the progress bar and the play button rebuild,
/// never the whole screen. Implement [onCompleted] to react to the end.
mixin AudioPlaybackMixin on SafeCubit<AudioPlayerState> {
  static const List<double> speeds = [0.75, 1.0, 1.25, 1.5, 2.0];

  static final ProgressBarState _zero = ProgressBarState(
    current: Duration.zero,
    buffered: Duration.zero,
    total: Duration.zero,
  );

  AudioPlayer? audioPlayer;
  final List<StreamSubscription<dynamic>> _subs = [];

  final ValueNotifier<ProgressBarState> progressNotifier = ValueNotifier(_zero);
  final ValueNotifier<ButtonState> buttonNotifier = ValueNotifier(
    ButtonState.paused,
  );

  /// The current surah finished playing.
  void onCompleted();

  /// Creates a fresh player and subscribes to its streams.
  AudioPlayer createPlayer() {
    final player = AudioPlayer();
    audioPlayer = player;
    progressNotifier.value = _zero;
    _subs
      ..add(player.playerStateStream.listen((s) => _onPlayerState(player, s)))
      ..add(
        player.positionStream.listen((position) {
          final old = progressNotifier.value;
          progressNotifier.value = ProgressBarState(
            current: position,
            buffered: old.buffered,
            total: old.total,
          );
        }),
      )
      ..add(
        player.bufferedPositionStream.listen((buffered) {
          final old = progressNotifier.value;
          progressNotifier.value = ProgressBarState(
            current: old.current,
            buffered: buffered,
            total: old.total,
          );
        }),
      )
      ..add(
        player.durationStream.listen((total) {
          final old = progressNotifier.value;
          progressNotifier.value = ProgressBarState(
            current: old.current,
            buffered: old.buffered,
            total: total ?? Duration.zero,
          );
        }),
      );
    return player;
  }

  void _onPlayerState(AudioPlayer player, PlayerState playerState) {
    if (isClosed) return;
    switch (playerState.processingState) {
      case ProcessingState.loading:
      case ProcessingState.buffering:
        buttonNotifier.value = ButtonState.loading;
      case ProcessingState.completed:
        player.seek(Duration.zero);
        player.pause();
        buttonNotifier.value = ButtonState.paused;
        onCompleted();
      case ProcessingState.idle:
      case ProcessingState.ready:
        buttonNotifier.value = playerState.playing
            ? ButtonState.playing
            : ButtonState.paused;
    }
  }

  Future<void> disposePlayer() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    final p = audioPlayer;
    audioPlayer = null;
    if (p != null) {
      try {
        await p.stop();
      } catch (_) {}
      await p.dispose();
    }
  }

  void seek(Duration position) => audioPlayer?.seek(position);

  Future<void> play() async => audioPlayer?.play();

  Future<void> pause() async => audioPlayer?.pause();

  /// Stops playback (e.g. when leaving the screen).
  Future<void> stop() async {
    await audioPlayer?.pause();
    await audioPlayer?.stop();
  }

  /// Cycles through the available playback speeds.
  Future<void> cycleSpeed() async {
    final i = speeds.indexOf(state.speed);
    final next = speeds[(i + 1) % speeds.length];
    emit(state.copyWith(speed: next));
    await audioPlayer?.setSpeed(next);
  }

  Future<void> toggleMute() async {
    final muted = !state.muted;
    emit(state.copyWith(muted: muted));
    await audioPlayer?.setVolume(muted ? 0 : 1);
  }
}
