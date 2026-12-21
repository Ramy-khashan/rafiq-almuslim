part of 'azkar_details_cubit.dart';

class AzkarDetailsState extends Equatable {
  const AzkarDetailsState({
    this.status = LoadStatus.loading,
    this.azkar = const [],
    this.counters = const [],
    this.pageIndex = 0,
    this.showEnglish = false,
    this.playingIndex = -1,
    this.audioErrorStamp = 0,
  });

  final LoadStatus status;
  final List<AzkarModel> azkar;

  /// Taps counted per zikr, same length as [azkar].
  final List<int> counters;
  final int pageIndex;
  final bool showEnglish;

  /// Index of the zikr whose audio is playing, -1 when none.
  final int playingIndex;

  /// Bumped on every playback failure (one-shot snackbar).
  final int audioErrorStamp;

  AzkarDetailsState copyWith({
    LoadStatus? status,
    List<AzkarModel>? azkar,
    List<int>? counters,
    int? pageIndex,
    bool? showEnglish,
    int? playingIndex,
    int? audioErrorStamp,
  }) => AzkarDetailsState(
    status: status ?? this.status,
    azkar: azkar ?? this.azkar,
    counters: counters ?? this.counters,
    pageIndex: pageIndex ?? this.pageIndex,
    showEnglish: showEnglish ?? this.showEnglish,
    playingIndex: playingIndex ?? this.playingIndex,
    audioErrorStamp: audioErrorStamp ?? this.audioErrorStamp,
  );

  @override
  List<Object> get props => [
    status,
    azkar,
    counters,
    pageIndex,
    showEnglish,
    playingIndex,
    audioErrorStamp,
  ];
}
