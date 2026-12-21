import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../../core/services/download/file_downloader.dart';
import '../../../../core/services/download/storage_paths.dart';
import '../../../../core/utils/constant/app_assets.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../audio_player/controller/audio_player_cubit.dart';
import '../model/hifz_models.dart';

part 'hifz_state.dart';

/// Memorization player: downloads the range's ayahs once, then plays each
/// ayah [HifzSettings.ayahRepeat] times and the range
/// [HifzSettings.rangeRepeat] times, pausing [HifzSettings.gapSeconds]
/// after each recitation.
class HifzCubit extends SafeCubit<HifzState> {
  HifzCubit({
    required this.surahNumber,
    required this.surahName,
    required this.settings,
  }) : super(HifzState(steps: buildHifzPlan(settings)));

  final int surahNumber;
  final String surahName;
  final HifzSettings settings;

  static HifzCubit get(BuildContext context) =>
      BlocProvider.of<HifzCubit>(context);

  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  CancelToken? _cancel;
  Timer? _gap;

  /// Index reported last, to notice a step change and a loop wrap.
  int _lastIndex = 0;

  /// Step a seek is heading to. Until the player reports it, index events
  /// are stale (the old item) and must not trigger another skip, or two
  /// skips would chase each other forever.
  int? _seekTarget;

  void _seek(int i) {
    final p = _player;
    if (p == null) return;
    _seekTarget = i;
    p.seek(Duration.zero, index: i).whenComplete(() {
      if (_seekTarget == i) _seekTarget = null;
    });
  }

  /// Downloads the ayahs (kept for next time) and starts playing.
  Future<void> start() async {
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    emit(state.copyWith(status: HifzStatus.preparing, prepared: 0));
    final files = <int, File>{};
    try {
      final dir = Directory(
        '${AppStorage.root.path}/hifz/${settings.reciter.folder}',
      );
      for (var a = settings.from; a <= settings.to; a++) {
        final f = File(
          '${dir.path}/${settings.reciter.fileName(surahNumber, a)}',
        );
        if (!await f.exists()) {
          await FileDownloader.download(
            settings.reciter.url(surahNumber, a),
            f,
            cancelToken: cancel,
          );
        }
        files[a] = f;
        emit(state.copyWith(prepared: a - settings.from + 1));
      }
    } catch (e) {
      if (cancel.isCancelled) return;
      debugPrint('HifzCubit: download failed: $e');
      emit(state.copyWith(status: HifzStatus.error));
      return;
    }
    await _play(files);
  }

  Future<void> _play(Map<int, File> files) async {
    try {
      // just_audio_background allows a single player.
      await sl<AudioPlayerCubit>().release();
      final art = await AppAssets.getArtUri();
      final p = _player = AudioPlayer();
      _subs
        ..add(p.playerStateStream.listen(_onPlayerState))
        ..add(p.currentIndexStream.listen(_onIndex))
        ..add(p.positionDiscontinuityStream.listen(_onDiscontinuity));
      await p.setAudioSources([
        for (var i = 0; i < state.steps.length; i++)
          AudioSource.file(
            files[state.steps[i].ayah]!.path,
            tag: MediaItem(
              id: 'hifz-$surahNumber-$i',
              title: '$surahName - الآية ${state.steps[i].ayah}',
              album: 'وضع الحفظ',
              artUri: art,
            ),
          ),
      ]);
      await p.setLoopMode(settings.isContinuous ? LoopMode.all : LoopMode.off);
      emit(state.copyWith(status: HifzStatus.ready, index: 0, round: 1));
      p.play();
    } catch (e) {
      debugPrint('HifzCubit: playback failed: $e');
      emit(state.copyWith(status: HifzStatus.error));
    }
  }

  void _onPlayerState(PlayerState s) {
    if (s.processingState == ProcessingState.completed) {
      emit(state.copyWith(playing: false, finished: true));
      return;
    }
    // While waiting out the gap the player is paused but the session runs.
    final playing = s.playing || _gap != null;
    if (playing != state.playing) emit(state.copyWith(playing: playing));
  }

  LoopMode get _normalLoop =>
      settings.isContinuous ? LoopMode.all : LoopMode.off;

  /// A locked ayah started again: count it and give the gap.
  void _onDiscontinuity(PositionDiscontinuity d) {
    if (!state.locked ||
        d.reason != PositionDiscontinuityReason.autoAdvance ||
        d.previousEvent.currentIndex != d.event.currentIndex) {
      return;
    }
    emit(state.copyWith(lockCount: state.lockCount + 1));
    if (settings.gapSeconds > 0 && (_player?.playing ?? false)) {
      _pauseForGap();
    }
  }

  /// Repeats the current ayah without limit, or goes back to the plan.
  Future<void> toggleLock() async {
    final p = _player;
    if (p == null) return;
    final on = !state.locked;
    await p.setLoopMode(on ? LoopMode.one : _normalLoop);
    emit(state.copyWith(locked: on, lockCount: 1, finished: false));
    if (on && !p.playing && _gap == null) {
      if (p.processingState == ProcessingState.completed) {
        _seek(state.index);
      }
      p.play();
    }
  }

  /// The first step from [from] whose ayah is not memorized (wrapping
  /// around when continuous), or null.
  int? _nextOpen(int from, Set<int> memo) {
    for (var i = from; i < state.steps.length; i++) {
      if (!memo.contains(state.steps[i].ayah)) return i;
    }
    if (settings.isContinuous) {
      for (var i = 0; i < from && i < state.steps.length; i++) {
        if (!memo.contains(state.steps[i].ayah)) return i;
      }
    }
    return null;
  }

  /// "حفظتها": skips this ayah for the rest of the session and moves on.
  Future<void> markMemorized() async {
    final p = _player;
    if (p == null) return;
    final memo = {...state.memorized, state.step.ayah};
    if (state.locked) await p.setLoopMode(_normalLoop);
    emit(state.copyWith(memorized: memo, locked: false, lockCount: 1));
    final next = _nextOpen(state.index + 1, memo);
    if (next == null) {
      _stopAtEnd();
      return;
    }
    _jumpTo(next);
  }

  void _stopAtEnd() {
    _gap?.cancel();
    _gap = null;
    _player?.pause();
    emit(state.copyWith(playing: false, finished: true));
  }

  void _jumpTo(int i) {
    final p = _player;
    if (p == null) return;
    _gap?.cancel();
    _gap = null;
    final wrapped = settings.isContinuous && i < state.index;
    _lastIndex = i;
    emit(
      state.copyWith(
        index: i,
        finished: false,
        round: wrapped ? state.round + 1 : null,
      ),
    );
    _seek(i);
    if (!p.playing) p.play();
  }

  void _onIndex(int? i) {
    if (i == null) return;
    if (_seekTarget != null) {
      if (i != _seekTarget) return; // the old item, before the seek lands
      _seekTarget = null;
    }
    if (i == state.index && i == _lastIndex) return;
    // Memorized ayahs are passed over.
    if (state.memorized.isNotEmpty &&
        i < state.steps.length &&
        state.memorized.contains(state.steps[i].ayah)) {
      final next = _nextOpen(i, state.memorized);
      if (next == null) {
        _stopAtEnd();
      } else if (next != i) {
        _jumpTo(next);
      }
      return;
    }
    final wrapped = settings.isContinuous && i < _lastIndex;
    final moved = i != _lastIndex;
    _lastIndex = i;
    emit(
      state.copyWith(
        index: i,
        finished: false,
        round: wrapped ? state.round + 1 : null,
      ),
    );
    if (moved && settings.gapSeconds > 0 && (_player?.playing ?? false)) {
      _pauseForGap();
    }
  }

  /// Holds the next recitation back so the child can repeat the last one.
  void _pauseForGap() {
    _gap?.cancel();
    _player?.pause();
    _gap = Timer(Duration(seconds: settings.gapSeconds), () {
      _gap = null;
      _player?.play();
    });
    emit(state.copyWith(playing: true));
  }

  void togglePlay() {
    final p = _player;
    if (p == null) return;
    if (state.playing) {
      _gap?.cancel();
      _gap = null;
      p.pause();
      emit(state.copyWith(playing: false));
    } else {
      if (state.finished) {
        // Start over, with everything to hear again.
        _lastIndex = 0;
        emit(state.copyWith(round: 1, finished: false, memorized: const {}));
        _seek(0);
      }
      p.play();
    }
  }

  /// Jumps to the first recitation of the previous / next ayah.
  void skipAyah(int delta) {
    final p = _player;
    if (p == null) return;
    final cur = state.step;
    final target = (cur.ayah + delta).clamp(settings.from, settings.to);
    final i = state.steps.indexWhere(
      (s) => s.round == cur.round && s.ayah == target && s.repetition == 1,
    );
    if (i < 0) return;
    if (state.locked) emit(state.copyWith(lockCount: 1));
    _gap?.cancel();
    _gap = null;
    _lastIndex = i;
    emit(state.copyWith(index: i, finished: false));
    _seek(i);
    if (!p.playing) p.play();
  }

  @override
  Future<void> close() async {
    _cancel?.cancel();
    _gap?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    try {
      await _player?.dispose();
    } catch (_) {}
    return super.close();
  }
}
