import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../../core/models/quran_models.dart';
import '../../../../core/services/data_init/data_init_service.dart';
import '../../../../core/utils/constant/app_assets.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';
import '../../audio_player/controller/audio_player_cubit.dart';

part 'surah_state.dart';
part 'mixins/surah_audio_mixin.dart';
part 'mixins/surah_display_mixin.dart';

/// Text reader for one surah: ayahs (Arabic, tafseer, English) and recitation.
///
/// * [SurahDisplayMixin] - font size, tafseer / translation toggles;
/// * [SurahAudioMixin] - full-surah and per-ayah playback.
class SurahCubit extends SafeCubit<SurahState>
    with SurahDisplayMixin, SurahAudioMixin {
  /// [surahNumber] is 1-based.
  SurahCubit({required this.surahNumber, required this.surahName})
    : super(const SurahState()) {
    loadDisplayPrefs();
  }

  final int surahNumber;
  final String surahName;

  static SurahCubit get(BuildContext context) =>
      BlocProvider.of<SurahCubit>(context);

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final data = await DataInitService.instance.getQuranSurah(surahNumber);
      if (data.isEmpty) {
        emit(state.copyWith(status: LoadStatus.failure));
        return;
      }
      emit(
        state.copyWith(
          status: LoadStatus.success,
          ayahs: List.unmodifiable(data),
        ),
      );
      await prepareAudio(data, surahName);
    } catch (_) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  @override
  Future<void> close() async {
    await disposeAudio();
    return super.close();
  }
}
