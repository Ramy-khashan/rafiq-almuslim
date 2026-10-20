part of '../surah_cubit.dart';

/// Reader display options, persisted in preferences.
mixin SurahDisplayMixin on SafeCubit<SurahState> {
  static const double minFontSize = 18;
  static const double maxFontSize = 40;

  void loadDisplayPrefs() {
    final size =
        double.tryParse(PreferenceUtils.getString(StorageKey.fontSize, "21")) ??
        21;
    emit(
      state.copyWith(
        fontSize: size.clamp(minFontSize, maxFontSize).toDouble(),
        showEnglish: PreferenceUtils.getString(StorageKey.surahEn) == "true",
        showTafseer: PreferenceUtils.getString(StorageKey.tafseer) == "true",
      ),
    );
  }

  void changeSize(double size) {
    emit(state.copyWith(fontSize: size));
    PreferenceUtils.setString(StorageKey.fontSize, size.toString());
  }

  void setShowEnglish(bool value) {
    emit(state.copyWith(showEnglish: value));
    PreferenceUtils.setString(StorageKey.surahEn, value.toString());
  }

  void setShowTafseer(bool value) {
    emit(state.copyWith(showTafseer: value));
    PreferenceUtils.setString(StorageKey.tafseer, value.toString());
  }

  void setFontPanelVisible(bool show) {
    if (show != state.showFontPanel) {
      emit(state.copyWith(showFontPanel: show));
    }
  }
}
