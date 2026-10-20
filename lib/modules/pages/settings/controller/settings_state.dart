part of 'settings_cubit.dart';

enum SettingsNoticeType { error, batteryPrompt }

/// One-shot UI event (snackbar / dialog). [stamp] makes repeats distinct.
class SettingsNotice extends Equatable {
  final SettingsNoticeType type;
  final String? message;
  final int stamp;

  SettingsNotice.error(String this.message)
    : type = SettingsNoticeType.error,
      stamp = DateTime.now().microsecondsSinceEpoch;

  SettingsNotice.batteryPrompt()
    : type = SettingsNoticeType.batteryPrompt,
      message = null,
      stamp = DateTime.now().microsecondsSinceEpoch;

  @override
  List<Object?> get props => [type, message, stamp];
}

class SettingsState extends Equatable {
  const SettingsState({
    this.prayers = const [false, false, false, false, false],
    this.azkar = false,
    this.fridayAzkar = false,
    this.azanSound = true,
    this.busy = false,
    this.notice,
  });

  /// Prayer alert flags, indexed by [PrayerKind].
  final List<bool> prayers;
  final bool azkar;
  final bool fridayAzkar;
  final bool azanSound;

  /// True while an async change runs; the UI disables its controls.
  final bool busy;
  final SettingsNotice? notice;

  bool isPrayerOn(PrayerKind k) => prayers[k.index];

  SettingsState copyWith({
    List<bool>? prayers,
    bool? azkar,
    bool? fridayAzkar,
    bool? azanSound,
    bool? busy,
    SettingsNotice? notice,
  }) => SettingsState(
    prayers: prayers ?? this.prayers,
    azkar: azkar ?? this.azkar,
    fridayAzkar: fridayAzkar ?? this.fridayAzkar,
    azanSound: azanSound ?? this.azanSound,
    busy: busy ?? this.busy,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    prayers,
    azkar,
    fridayAzkar,
    azanSound,
    busy,
    notice,
  ];
}
