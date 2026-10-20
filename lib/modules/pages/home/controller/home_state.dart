part of 'home_cubit.dart';

/// A user-facing (Arabic) one-shot message, e.g. a location failure.
class HomeMessage extends Equatable {
  final String text;
  final int stamp;
  HomeMessage(this.text) : stamp = DateTime.now().microsecondsSinceEpoch;

  @override
  List<Object> get props => [text, stamp];
}

class HomeState extends Equatable {
  const HomeState({
    this.isLoading = false,
    this.hasTimes = false,
    this.prayTimes = const [],
    this.message,
    this.usingDefaultLocation = false,
  });

  /// True when no location was shared and the times are Cairo's.
  final bool usingDefaultLocation;

  /// True while today's times are being (re)computed.
  final bool isLoading;

  /// True once a location is known and today's times were computed.
  final bool hasTimes;

  /// Today's five prayers, formatted for display.
  final List<PrayTimeModel> prayTimes;

  final HomeMessage? message;

  HomeState copyWith({
    bool? isLoading,
    bool? hasTimes,
    List<PrayTimeModel>? prayTimes,
    HomeMessage? message,
    bool? usingDefaultLocation,
  }) => HomeState(
    isLoading: isLoading ?? this.isLoading,
    hasTimes: hasTimes ?? this.hasTimes,
    prayTimes: prayTimes ?? this.prayTimes,
    message: message ?? this.message,
    usingDefaultLocation: usingDefaultLocation ?? this.usingDefaultLocation,
  );

  @override
  List<Object?> get props => [
    isLoading,
    hasTimes,
    prayTimes,
    message,
    usingDefaultLocation,
  ];
}
