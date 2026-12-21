part of 'hifz_cubit.dart';

enum HifzStatus { preparing, ready, error }

class HifzState extends Equatable {
  const HifzState({
    required this.steps,
    this.status = HifzStatus.preparing,
    this.prepared = 0,
    this.index = 0,
    this.round = 1,
    this.playing = false,
    this.finished = false,
    this.locked = false,
    this.lockCount = 1,
    this.memorized = const {},
  });

  final List<HifzStep> steps;
  final HifzStatus status;

  /// Ayahs downloaded so far while preparing.
  final int prepared;

  /// Current position in [steps].
  final int index;

  /// Pass over the range; counts up past the plan when continuous.
  final int round;
  final bool playing;

  /// The whole plan was heard.
  final bool finished;

  /// The current ayah repeats until released ("كرّر بلا حد").
  final bool locked;

  /// Times the locked ayah was heard so far.
  final int lockCount;

  /// Ayahs marked as memorized: skipped for the rest of the session.
  final Set<int> memorized;

  /// Every ayah of the range was marked memorized.
  bool allMemorized(int ayahCount) => memorized.length >= ayahCount;

  HifzStep get step => steps[index.clamp(0, steps.length - 1)];

  HifzState copyWith({
    HifzStatus? status,
    int? prepared,
    int? index,
    int? round,
    bool? playing,
    bool? finished,
    bool? locked,
    int? lockCount,
    Set<int>? memorized,
  }) => HifzState(
    steps: steps,
    status: status ?? this.status,
    prepared: prepared ?? this.prepared,
    index: index ?? this.index,
    round: round ?? this.round,
    playing: playing ?? this.playing,
    finished: finished ?? this.finished,
    locked: locked ?? this.locked,
    lockCount: lockCount ?? this.lockCount,
    memorized: memorized ?? this.memorized,
  );

  @override
  List<Object?> get props => [
    steps,
    status,
    prepared,
    index,
    round,
    playing,
    finished,
    locked,
    lockCount,
    memorized,
  ];
}
