import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../../core/models/audio_models.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/audio_download/audio_download_repository.dart';
import '../../../../core/utils/constant/app_assets.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../../core/utils/functions/service_locator.dart';

part 'audio_player_state.dart';
part 'mixins/audio_playback_mixin.dart';
part 'mixins/audio_download_mixin.dart';

/// Full-surah player for one reciter's moshaf.
///
/// App-wide (registered in the service locator and provided by `QuranApp`)
/// so playback survives leaving the player screen; the home shell shows a
/// mini player while [AudioPlayerState.isReady].
///
/// * [AudioPlaybackMixin] - the player, its stream subscriptions and the
///   play / pause / seek / speed / volume controls;
/// * [AudioDownloadMixin] - offline copy of the current surah.
class AudioPlayerCubit extends SafeCubit<AudioPlayerState>
    with AudioPlaybackMixin, AudioDownloadMixin {
  AudioPlayerCubit() : super(const AudioPlayerState());

  static AudioPlayerCubit get(BuildContext context) => BlocProvider.of(context);

  String serverLink = "";
  int _initToken = 0;

  @override
  String get server => serverLink;

  /// Starts [args], unless that exact surah is already loaded (e.g. opening
  /// the player again from the mini player's list), so it never restarts.
  Future<void> open(AudioPlayerArgs args) async {
    final same =
        audioPlayer != null &&
        state.isReady &&
        args.serverLink == serverLink &&
        args.reciterId == reciterId &&
        args.moshafId == moshafId &&
        args.index == state.index;
    if (same) return;
    await init(
      serverLink: args.serverLink,
      index: args.index,
      surahs: args.surahs,
      reciterId: args.reciterId,
      moshafId: args.moshafId,
      reciterName: args.reciterName,
    );
  }

  /// Stops playback and frees the player (hides the mini player).
  /// just_audio_background allows one player at a time, so screens with
  /// their own player call this before creating it.
  Future<void> release() async {
    _initToken++;
    await disposePlayer();
    buttonNotifier.value = ButtonState.paused;
    emit(
      state.copyWith(
        surahs: const [],
        index: 0,
        reciterName: () => null,
        errorMessage: () => null,
      ),
    );
  }

  Future<void> init({
    required String serverLink,
    required int index,
    required List<SurahModel> surahs,
    int? reciterId,
    int? moshafId,
    String? reciterName,
  }) async {
    final token = ++_initToken;
    try {
      await disposePlayer();
      if (isClosed || token != _initToken) return;
      this.serverLink = serverLink;
      this.reciterId = reciterId;
      this.moshafId = moshafId;
      emit(
        state.copyWith(
          surahs: List.unmodifiable(surahs),
          index: index,
          reciterName: () => reciterName,
          errorMessage: () => null,
        ),
      );
      final player = createPlayer();
      final surah = surahs[index];
      final tag = MediaItem(
        id: 'reciter-${reciterId ?? 0}-${moshafId ?? 0}-${surah.url}',
        title: surah.name,
        artUri: await AppAssets.getArtUri(),
      );
      // Prefer the downloaded file when this surah is stored on the device.
      final local = localFileFor(surah);
      await player.setAudioSource(
        local != null
            ? AudioSource.file(local.path, tag: tag)
            : AudioSource.uri(
                Uri.parse((serverLink + surah.url).trim()),
                tag: tag,
              ),
      );
      if (isClosed || token != _initToken) return;
      await player.setSpeed(state.speed);
      await player.setVolume(state.muted ? 0 : 1);
      player.play();
    } catch (e) {
      debugPrint(e.toString());
      if (isClosed || token != _initToken) return;
      buttonNotifier.value = ButtonState.paused;
      emit(
        state.copyWith(
          errorMessage: () =>
              'تعذّر تشغيل التلاوة، تحقق من اتصالك بالإنترنت أو حمّل السورة',
        ),
      );
    }
  }

  @override
  void onCompleted() {
    if (state.index < state.surahs.length - 1) changeSurah(true);
  }

  Future<void> changeSurah(bool next) async {
    var index = state.index;
    if (next) {
      if (index >= state.surahs.length - 1) {
        // Last surah reached: stop instead of restarting it.
        await pause();
        return;
      }
      index++;
    } else if (index > 0) {
      index--;
    }
    await init(
      serverLink: serverLink,
      index: index,
      surahs: state.surahs,
      reciterId: reciterId,
      moshafId: moshafId,
      reciterName: state.reciterName,
    );
  }

  @override
  Future<void> close() async {
    _initToken++;
    await disposePlayer();
    progressNotifier.dispose();
    buttonNotifier.dispose();
    return super.close();
  }
}
