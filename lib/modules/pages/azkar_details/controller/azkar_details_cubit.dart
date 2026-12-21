import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../../core/models/azkar_models.dart';
import '../../../../core/repository/azkar/azkar_audio_repository.dart';
import '../../../../core/services/data_init/data_init_service.dart';
import '../../../../core/utils/constant/app_assets.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';
import '../../../../core/utils/functions/zikr_repeat.dart';
import '../../audio_player/controller/audio_player_cubit.dart';

part 'azkar_details_state.dart';
part 'mixins/azkar_counter_mixin.dart';
part 'mixins/azkar_audio_mixin.dart';

/// One azkar category, one zikr per page.
///
/// * [AzkarCounterMixin] - repetition counters;
/// * [AzkarAudioMixin] - per-zikr audio.
class AzkarDetailsCubit extends SafeCubit<AzkarDetailsState>
    with AzkarCounterMixin, AzkarAudioMixin {
  AzkarDetailsCubit({required this.id, required this.title})
    : super(
        AzkarDetailsState(
          showEnglish: PreferenceUtils.getString(StorageKey.azkarEn) == "true",
        ),
      );

  /// Category id (see `AzkarData`).
  final int id;

  /// Category title, shown on share images.
  final String title;

  static AzkarDetailsCubit get(BuildContext context) =>
      BlocProvider.of<AzkarDetailsCubit>(context);

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final data = await DataInitService.instance.getAzkar(id);
      emit(
        state.copyWith(
          status: data.isEmpty ? LoadStatus.failure : LoadStatus.success,
          azkar: List.unmodifiable(data),
          counters: List.unmodifiable(List.filled(data.length, 0)),
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  void setShowEnglish(bool value) {
    emit(state.copyWith(showEnglish: value));
    PreferenceUtils.setString(StorageKey.azkarEn, value.toString());
  }

  void onPageChanged(int index) => emit(state.copyWith(pageIndex: index));

  @override
  Future<void> close() async {
    await disposeAudio();
    return super.close();
  }
}
