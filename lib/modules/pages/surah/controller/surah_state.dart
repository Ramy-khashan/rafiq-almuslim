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
    int? audioErrorStamp,
  }) => SurahState(
    status: status ?? this.status,
    ayahs: ayahs ?? this.ayahs,
    fontSize: fontSize ?? this.fontSize,
    showEnglish: showEnglish ?? this.showEnglish,
    showTafseer: showTafseer ?? this.showTafseer,
    showFontPanel: showFontPanel ?? this.showFontPanel,
    isPlaying: isPlaying ?? this.isPlaying,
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
    audioErrorStamp,
  ];
}
