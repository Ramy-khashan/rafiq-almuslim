part of 'surah_cubit.dart';

class SurahState extends Equatable {
  const SurahState({
    this.status = LoadStatus.loading,
    this.ayahs = const [],
    this.fontSize = 21,
    this.showEnglish = false,
    this.showTafseer = false,
    this.showFontPanel = false,
    this.isPlaying = false,
    this.playingAyah = -1,
    this.audioErrorStamp = 0,
  });

  final LoadStatus status;
  final List<QuranModel> ayahs;

  /// Ayah font size chosen by the user (design px).
  final double fontSize;
  final bool showEnglish;
  final bool showTafseer;

  /// The display options panel is open.
  final bool showFontPanel;
  final bool isPlaying;

  /// The ayah loaded on its own (its button was pressed), or -1 when the
  /// whole surah is loaded / nothing is.
  final int playingAyah;

  /// The whole-surah recitation is playing.
  bool get isPlayingSurah => isPlaying && playingAyah < 0;

  /// Bumped on every playback failure (one-shot snackbar).
  final int audioErrorStamp;

  SurahState copyWith({
    LoadStatus? status,
    List<QuranModel>? ayahs,
    double? fontSize,
    bool? showEnglish,
    bool? showTafseer,
    bool? showFontPanel,
    bool? isPlaying,
    int? playingAyah,
    int? audioErrorStamp,
  }) => SurahState(
    status: status ?? this.status,
    ayahs: ayahs ?? this.ayahs,
    fontSize: fontSize ?? this.fontSize,
    showEnglish: showEnglish ?? this.showEnglish,
    showTafseer: showTafseer ?? this.showTafseer,
    showFontPanel: showFontPanel ?? this.showFontPanel,
    isPlaying: isPlaying ?? this.isPlaying,
    playingAyah: playingAyah ?? this.playingAyah,
    audioErrorStamp: audioErrorStamp ?? this.audioErrorStamp,
  );

  @override
  List<Object> get props => [
    status,
    ayahs,
    fontSize,
    showEnglish,
    showTafseer,
    showFontPanel,
    isPlaying,
    playingAyah,
    audioErrorStamp,
  ];
}
