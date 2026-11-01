import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'azan_voices.dart';
import 'prayer_times_repository.dart';

/// The user's azan and pre-prayer reminder choices, read from prefs.
class AzanSettings {
  const AzanSettings({
    required this.sound,
    required this.voice,
    required this.fajrVoice,
    required this.volume,
    required this.preAlert,
    required this.preMinutes,
    required this.preVoice,
  });

  /// Play the azan (false: default notification sound).
  final bool sound;

  /// Voice for every prayer, and for Fajr when [fajrVoice] is empty.
  final String voice;

  /// Fajr's own voice; '' means "same as the others".
  final String fajrVoice;

  /// 0..1 of the alarm stream while the azan plays (Android).
  final double volume;

  final bool preAlert;
  final int preMinutes;

  /// Speak «اقتربت صلاة العصر» with the Arabic voice (Android).
  final bool preVoice;

  static const double defaultVolume = 0.8;
  static const int defaultPreMinutes = 10;
  static const List<int> preMinuteOptions = [5, 10, 15, 20, 30];

  static AzanSettings read() => AzanSettings(
    sound: PreferenceUtils.getBool(StorageKey.azanSoundEnabled, true),
    voice: PreferenceUtils.getString(
      StorageKey.azanVoice,
      AzanVoices.defaultId,
    ),
    fajrVoice: PreferenceUtils.getString(StorageKey.azanFajrVoice, ''),
    volume: PreferenceUtils.getDouble(StorageKey.azanVolume, defaultVolume),
    preAlert: PreferenceUtils.getBool(StorageKey.preAlertEnabled),
    preMinutes: PreferenceUtils.getInt(
      StorageKey.preAlertMinutes,
      defaultPreMinutes,
    ),
    preVoice: PreferenceUtils.getBool(StorageKey.preAlertVoice, true),
  );

  String voiceFor(PrayerKind kind) =>
      kind == PrayerKind.fajr && fajrVoice.isNotEmpty ? fajrVoice : voice;

  /// «عشر دقائق», «ربع ساعة»… as said aloud and shown in the reminder.
  static String spokenMinutes(int m) => switch (m) {
    5 => 'خمس دقائق',
    10 => 'عشر دقائق',
    15 => 'ربع ساعة',
    20 => 'عشرين دقيقة',
    30 => 'نصف ساعة',
    _ => '$m دقيقة',
  };
}
