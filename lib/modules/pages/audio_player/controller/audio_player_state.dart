part of 'audio_player_cubit.dart';

class AudioPlayerState extends Equatable {
  const AudioPlayerState({
    this.surahs = const [],
    this.index = 0,
    this.speed = 1.0,
    this.muted = false,
    this.reciterName,
    this.errorMessage,
  });

  final List<SurahModel> surahs;

  /// Index of the surah being played in [surahs].
  final int index;
  final double speed;
  final bool muted;
  final String? reciterName;

  /// Arabic message when the current surah could not be played.
  final String? errorMessage;

  bool get isReady => surahs.isNotEmpty;
  SurahModel get surah => surahs[index];

  AudioPlayerState copyWith({
    List<SurahModel>? surahs,
    int? index,
    double? speed,
    bool? muted,
    String? Function()? reciterName,
    String? Function()? errorMessage,
  }) => AudioPlayerState(
    surahs: surahs ?? this.surahs,
    index: index ?? this.index,
    speed: speed ?? this.speed,
    muted: muted ?? this.muted,
    reciterName: reciterName != null ? reciterName() : this.reciterName,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );

  @override
  List<Object?> get props => [
    surahs,
    index,
    speed,
    muted,
    reciterName,
    errorMessage,
  ];
}
