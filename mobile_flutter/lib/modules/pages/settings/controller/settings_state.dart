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
    this.azanVoice = 'default',
    this.fajrVoice = '',
    this.azanVolume = 0.8,
    this.preAlert = false,
    this.preMinutes = 10,
    this.preVoice = true,
    this.busy = false,
    this.notice,
  });

  /// Prayer alert flags, indexed by [PrayerKind].
  final List<bool> prayers;
  final bool azkar;
  final bool fridayAzkar;
  final bool azanSound;

  /// Azan voice id ([AzanVoices]) for every prayer.
  final String azanVoice;

  /// Fajr's own voice id; '' = same as [azanVoice].
  final String fajrVoice;

  /// 0..1 of the alarm stream while the azan plays (Android).
  final double azanVolume;

  /// Reminder «اقتربت صلاة …» [preMinutes] before each enabled prayer.
  final bool preAlert;
  final int preMinutes;

  /// Speak the reminder with the Arabic voice (Android).
  final bool preVoice;

  /// True while an async change runs; the UI disables its controls.
  final bool busy;
  final SettingsNotice? notice;

  bool isPrayerOn(PrayerKind k) => prayers[k.index];

  SettingsState copyWith({
    List<bool>? prayers,
    bool? azkar,
    bool? fridayAzkar,
    bool? azanSound,
    String? azanVoice,
    String? fajrVoice,
    double? azanVolume,
    bool? preAlert,
    int? preMinutes,
    bool? preVoice,
    bool? busy,
    SettingsNotice? notice,
  }) => SettingsState(
    prayers: prayers ?? this.prayers,
    azkar: azkar ?? this.azkar,
    fridayAzkar: fridayAzkar ?? this.fridayAzkar,
    azanSound: azanSound ?? this.azanSound,
    azanVoice: azanVoice ?? this.azanVoice,
    fajrVoice: fajrVoice ?? this.fajrVoice,
    azanVolume: azanVolume ?? this.azanVolume,
    preAlert: preAlert ?? this.preAlert,
    preMinutes: preMinutes ?? this.preMinutes,
    preVoice: preVoice ?? this.preVoice,
    busy: busy ?? this.busy,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    prayers,
    azkar,
    fridayAzkar,
    azanSound,
    azanVoice,
    fajrVoice,
    azanVolume,
    preAlert,
    preMinutes,
    preVoice,
    busy,
    notice,
  ];
}
