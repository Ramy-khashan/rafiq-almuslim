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
  // First-run data download completion flags
  static const String azkarDataReady = "azkar_data_ready";
  static const String quranDataReady = "quran_data_ready";
  static const String contentVersion = "content_version";
  static const String onboardingFlag = "onBoarding";
  // Prayer-times background service
  static const String azanSoundEnabled = "azan_sound_enabled";
  // Last "Unrestricted battery" prompt (epoch ms); asked again daily.
  static const String batteryPromptAt = "battery_prompt_at";
  static const String lastPrayerRefresh = "last_prayer_refresh";
  // Alarm health bookkeeping (epoch milliseconds)
  static const String lastScheduleAt = "alarm_last_schedule_at";
  static const String firstScheduleAt = "alarm_first_schedule_at";
  // Last colour scheme picked for share images
  static const String shareCardTheme = "share_card_theme";
  static const String scheduledThrough = "alarm_scheduled_through";
  static const String lastWorkerRunAt = "alarm_last_worker_run_at";
  static const String lastTimezoneId = "alarm_last_timezone_id";
  static const String oemTipShown = "oem_tip_shown";
  static const String alarmWarningDismissedSig = "alarm_warning_dismissed_sig";
  static const String alarmWarningDismissedAt = "alarm_warning_dismissed_at";
  // Theme + tasbih + mushaf reader
  static const String theme = "theme";
  static const String tasbihCount = "prayer";
  static const String lastReadSurahIndex = "last_read_surah_index";
  static const String lastReadPage = "last_read_page";
  static const String mushafBookmarks = "mushaf_bookmarks";
}
