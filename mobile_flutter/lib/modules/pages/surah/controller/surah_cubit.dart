import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../../core/models/mushaf_layout.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/services/reading/reading_positions.dart';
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
  SurahCubit({
    required this.surahNumber,
    required this.surahName,
    int? initialAyah,
  }) : resumed = initialAyah == null,
       startAyah =
           initialAyah ??
           ReadingPositions.ayahIn(ReadingMode.learn, surahNumber),
       super(const SurahState()) {
    visibleAyah.value = startAyah;
    loadDisplayPrefs();
  }

  final int surahNumber;
  final String surahName;

  /// 1-based ayah the list opens at.
  final int startAyah;

  /// [startAyah] is where reading stopped last time (not a requested ayah).
  final bool resumed;

  /// The ayah at the top of the screen (1-based), and its mushaf page.
  final ValueNotifier<int> visibleAyah = ValueNotifier(1);
  List<int> ayahPages = const [];

  int pageOf(int ayah) =>
      ayah >= 1 && ayah <= ayahPages.length ? ayahPages[ayah - 1] : 0;

  Timer? _saveTimer;

  /// The list scrolled: remembers the ayah (saved once scrolling settles).
  void onVisibleAyah(int ayah) {
    if (ayah == visibleAyah.value) return;
    visibleAyah.value = ayah;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), _savePosition);
  }

  Future<void> _savePosition() => ReadingPositions.save(
    ReadingMode.learn,
    ReadingSpot(
      surah: surahNumber,
      ayah: visibleAyah.value,
      page: pageOf(visibleAyah.value),
    ),
  );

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
      try {
        ayahPages = await MushafLayoutRepository.pagesOfSurah(surahNumber);
      } catch (_) {}
      emit(
        state.copyWith(
          status: LoadStatus.success,
          ayahs: List.unmodifiable(data),
        ),
      );
      _savePosition();
      await prepareAudio(data, surahName);
    } catch (_) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  @override
  Future<void> close() async {
    _saveTimer?.cancel();
    if (state.status == LoadStatus.success) await _savePosition();
    visibleAyah.dispose();
    await disposeAudio();
    return super.close();
  }
}
