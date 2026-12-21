class StorageKey {
  static const String latuitde = "latuitde";
  static const String longitude = "longitude";
  static const String fontSize = "font_size";
  static const String azkarEn = "azkar_en";
  static const String surahEn = "surah_en";
  static const String tafseer = "tafseer";
  static const String azkarNotification = "azkar_notification";
  static const String fridayAzkarNotification = "friday_azkar_notification";
  static const String azanFajrNotification = "azan_fajr_notification";
  static const String azanDhuhrNotification = "azan_dhuhr_notification";
  static const String azanAsrNotification = "azan_asr_notification";
  static const String azanMaghribNotification = "azan_maghrib_notification";
  static const String azanIshaNotification = "azan_isha_notification";
  static const String themeMode = "theme_mode";
  static const String onboardingDone = "onboarding_done";
  static const String lastPrayerScheduleDate = "last_prayer_schedule_date";

  static const String azkarDataReady = "azkar_data_ready";
  static const String quranDataReady = "quran_data_ready";
  static const String contentVersion = "content_version";
  static const String onboardingFlag = "onBoarding";

  static const String azanSoundEnabled = "azan_sound_enabled";
  static const String azanVoice = "azan_voice";
  static const String azanFajrVoice = "azan_fajr_voice";
  static const String azanVolume = "azan_volume";
  static const String preAlertEnabled = "pre_alert_enabled";
  static const String preAlertMinutes = "pre_alert_minutes";
  static const String preAlertVoice = "pre_alert_voice";

  static const String hifzSettings = "hifz_settings";
  static const String tafsirBook = "tafsir_book";

  // Hijri date, Ramadan and the developer preview.
  static const String hijriAdjust = "hijri_adjust";
  static const String devOccasion = "dev_occasion";
  static const String devRamadanDay = "dev_ramadan_day";
  static const String devUnlocked = "dev_unlocked";
  static const String ramadanGreetedYear = "ramadan_greeted_year";
  static String occasionGreeted(String occasion) => "greeted_$occasion";
  static const String seasonalIcon = "seasonal_icon";

  // Daily wird / khatma (one JSON record) and its reminders.
  static const String khatma = "khatma_state";
  static const String wirdRemindersOn = "wird_reminders_on";
  static const String wirdMorningMinutes = "wird_morning_minutes";
  static const String wirdEveningMinutes = "wird_evening_minutes";

  // Ramadan records, keyed by Hijri year: tarawih nights and challenges.
  static String tarawih(int year) => "tarawih_$year";
  static String ramadanChallenges(int year) => "ramadan_challenges_$year";
  static const String tarawihReminderOn = "tarawih_reminder_on";

  static const String batteryPromptAt = "battery_prompt_at";
  static const String lastPrayerRefresh = "last_prayer_refresh";

  static const String lastScheduleAt = "alarm_last_schedule_at";
  static const String firstScheduleAt = "alarm_first_schedule_at";

  static const String shareCardTheme = "share_card_theme";
  static const String scheduledThrough = "alarm_scheduled_through";
  static const String lastWorkerRunAt = "alarm_last_worker_run_at";
  static const String lastTimezoneId = "alarm_last_timezone_id";
  static const String oemTipShown = "oem_tip_shown";
  static const String alarmWarningDismissedSig = "alarm_warning_dismissed_sig";
  static const String alarmWarningDismissedAt = "alarm_warning_dismissed_at";

  static const String theme = "theme";
  static const String tasbihCount = "prayer";
  static const String lastReadSurahIndex = "last_read_surah_index";
  static const String lastReadPage = "last_read_page";
  static const String mushafBookmarks = "mushaf_bookmarks";
  static const String readingPositions = "reading_positions";
  static const String favorites = "favorites";
}
