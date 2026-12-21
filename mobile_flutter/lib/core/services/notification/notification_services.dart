import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../utils/constant/app_colors.dart';
import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'notification_router.dart';

// ─── Channel IDs ─────────────────────────────────────────────────────────────
const kAzkarChannelId = 'azkar_channel';
const kFridayChannelId = 'friday_channel';

/// Default-sound prayer channel (the "silent / default" azan option).
const kPrayerChannelId = 'prayer_channel';

/// Full azan sound. Android channel sound is immutable once created, hence
/// the `_v2` id: it carries `res/raw/azan.mp3`.
const kPrayerAzanChannelId = 'prayer_azan_v2';

/// iOS sound file bundled in the Runner target (<= 30 s).
const kIosAzanSound = 'azan.caf';

// ─── Notification ID ranges ──────────────────────────────────────────────────
const kAzkarIdBase = 100; // 100..105
const kAzkarSlots = 6;
const kFridayIds = [300, 301];

/// Daily wird and Ramadan reminders.
const kWorshipChannelId = 'worship_channel';

/// Wird: `400 + day*2 + slot` (slot 0 morning, 1 evening), days 0..3.
const kWirdIdBase = 400;

/// Tarawih: `420 + day`, days 0..3.
const kTarawihIdBase = 420;
const kWorshipDays = 4;

/// Eid / Arafah / Ashura / new year: `440 + day*2 + slot`, days 0..3.
const kOccasionIdBase = 440;

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  bool _initialized = false;

  /// Small status-bar icon is the logo's white silhouette; the coloured logo
  /// sits beside the text.
  static const _logo = DrawableResourceAndroidBitmap('notification_logo');
  static const _brand = AppColors.primary;

  // ── Initialise ─────────────────────────────────────────────────────────────
  Future<void> initNotification() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    await _resolveTimezone();

    const androidInit = AndroidInitializationSettings(
      '@drawable/ic_stat_notification',
    );
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
      onDidReceiveNotificationResponse: (r) =>
          NotificationRouter.handle(r.payload),
    );
    // A tap on one of our notifications launched the app.
    try {
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        NotificationRouter.handle(launch!.notificationResponse?.payload);
      }
    } catch (_) {}

    await _createChannels();

    _initialized = true;
    if (kDebugMode) debugPrint('NotificationService: initialized');
  }

  /// Sets `tz.local`. Scheduling in the wrong zone would fire every alarm at
  /// the wrong hour, so UTC is the very last resort: the detected zone is
  /// remembered in prefs for the background isolate, where the timezone
  /// plugin can fail, and a zone matching the current UTC offset is tried
  /// before giving up.
  Future<void> _resolveTimezone() async {
    tz.Location? loc;
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      loc = tz.getLocation(info.identifier);
      try {
        await PreferenceUtils.setString(
          StorageKey.lastTimezoneId,
          info.identifier,
        );
      } catch (_) {}
    } catch (e) {
      debugPrint('NotificationService: timezone detect failed: $e');
    }
    if (loc == null) {
      try {
        final saved = PreferenceUtils.getString(StorageKey.lastTimezoneId);
        if (saved.isNotEmpty) loc = tz.getLocation(saved);
      } catch (_) {}
    }
    loc ??= _locationForOffset(DateTime.now().timeZoneOffset);
    tz.setLocalLocation(loc ?? tz.UTC);
  }

  static tz.Location? _locationForOffset(Duration offset) {
    try {
      for (final l in tz.timeZoneDatabase.locations.values) {
        if (tz.TZDateTime.now(l).timeZoneOffset == offset) return l;
      }
    } catch (_) {}
    return null;
  }

  // ── Health probes (Android) ────────────────────────────────────────────────
  Future<bool?> notificationsEnabled() async {
    try {
      await _ensureInit();
      if (Platform.isAndroid) return await _android?.areNotificationsEnabled();
    } catch (e) {
      debugPrint('notificationsEnabled: $e');
    }
    return null;
  }

  Future<bool?> exactAlarmsAllowed() async {
    try {
      await _ensureInit();
      if (Platform.isAndroid) {
        return await _android?.canScheduleExactNotifications();
      }
    } catch (e) {
      debugPrint('exactAlarmsAllowed: $e');
    }
    return null;
  }

  /// Android importance (0 none .. 5 max) of the channel [id] as the user
  /// currently has it, or null when unknown / the channel does not exist.
  Future<int?> channelImportance(String id) async {
    try {
      await _ensureInit();
      final list = await _android?.getNotificationChannels();
      for (final c in list ?? const <AndroidNotificationChannel>[]) {
        if (c.id == id) return c.importance.value;
      }
    } catch (e) {
      debugPrint('channelImportance: $e');
    }
    return null;
  }

  /// All Android channels are created up front so the custom azan sound is
  /// registered before the first alarm fires (possibly with the app closed).
  Future<void> _createChannels() async {
    final android = _android;
    if (android == null) return;
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        kWorshipChannelId,
        'الورد ورمضان',
        description: 'تذكير بالورد اليومي وبصلاة التراويح',
        importance: Importance.high,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        kPrayerAzanChannelId,
        'الأذان',
        description: 'تنبيه دخول وقت الصلاة بصوت الأذان',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('azan'),
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        kPrayerChannelId,
        'مواقيت الصلاة (صوت افتراضي)',
        description: 'تنبيه دخول وقت الصلاة بصوت الإشعارات الافتراضي',
        importance: Importance.max,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        kAzkarChannelId,
        'الأذكار',
        description: 'إشعارات الأذكار اليومية',
        importance: Importance.high,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        kFridayChannelId,
        'أذكار الجمعة',
        description: 'تذكيرات يوم الجمعة',
        importance: Importance.high,
      ),
    );
  }

  // ── Request permissions ────────────────────────────────────────────────────
  Future<bool> requestPermissions() async {
    await _ensureInit();
    if (Platform.isIOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    } else if (Platform.isAndroid) {
      final impl = _android;
      final notifGranted = await impl?.requestNotificationsPermission();
      if (await impl?.canScheduleExactNotifications() != true) {
        await impl?.requestExactAlarmsPermission();
      }
      return notifGranted ?? false;
    }
    return false;
  }

  // ── Details ────────────────────────────────────────────────────────────────
  NotificationDetails _prayerDetails(String body, bool azanSound) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        azanSound ? kPrayerAzanChannelId : kPrayerChannelId,
        azanSound ? 'الأذان' : 'مواقيت الصلاة (صوت افتراضي)',
        channelDescription: 'إشعارات مواقيت الصلاة',
        importance: Importance.max,
        priority: Priority.max,
        icon: '@drawable/ic_stat_notification',
        largeIcon: _logo,
        color: _brand,
        category: AndroidNotificationCategory.alarm,
        styleInformation: BigTextStyleInformation(body),
        fullScreenIntent: true,
        sound: azanSound
            ? const RawResourceAndroidNotificationSound('azan')
            : null,
        audioAttributesUsage: azanSound
            ? AudioAttributesUsage.alarm
            : AudioAttributesUsage.notification,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: azanSound ? kIosAzanSound : null,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  NotificationDetails _simpleDetails(
    String channelId,
    String channelName,
    String description,
    String body,
  ) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: description,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_stat_notification',
        largeIcon: _logo,
        color: _brand,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  // ── Scheduling core ────────────────────────────────────────────────────────

  /// `zonedSchedule` with `exactAllowWhileIdle`; if exact alarms are denied
  /// (Android 12+ without the special permission) falls back to
  /// `inexactAllowWhileIdle` so the notification is still delivered.
  Future<void> _zoned({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required NotificationDetails details,
    required NotificationKind kind,
    DateTimeComponents? match,
  }) async {
    // Tapping it opens the notification's text (see NotificationRouter).
    final payload = NotificationPayload(
      kind: kind,
      title: title,
      body: body,
    ).encode();
    var mode = AndroidScheduleMode.exactAllowWhileIdle;
    if (Platform.isAndroid) {
      try {
        if (await _android?.canScheduleExactNotifications() == false) {
          mode = AndroidScheduleMode.inexactAllowWhileIdle;
        }
      } catch (_) {
        mode = AndroidScheduleMode.inexactAllowWhileIdle;
      }
    }
    Future<void> go(AndroidScheduleMode m) => _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: details,
      androidScheduleMode: m,
      matchDateTimeComponents: match,
      payload: payload,
    );
    try {
      await go(mode);
    } on PlatformException catch (e) {
      if (mode == AndroidScheduleMode.exactAllowWhileIdle &&
          e.code == 'exact_alarms_not_permitted') {
        await go(AndroidScheduleMode.inexactAllowWhileIdle);
      } else {
        rethrow;
      }
    }
  }

  // ── Prayer ─────────────────────────────────────────────────────────────────

  /// Schedules one prayer alert. Past times are ignored.
  Future<void> schedulePrayer({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required bool azanSound,
  }) async {
    await _ensureInit();
    final tzDate = tz.TZDateTime.from(when, tz.local);
    if (!tzDate.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _zoned(
      id: id,
      title: title,
      body: body,
      when: tzDate,
      details: _prayerDetails(body, azanSound),
      kind: NotificationKind.prayer,
    );
  }

  /// Reminder a few minutes before a prayer («اقتربت صلاة العصر»). Used
  /// where the native azan plugin is not available (iOS).
  Future<void> schedulePreAlert({
    required int id,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    await _ensureInit();
    final tzDate = tz.TZDateTime.from(when, tz.local);
    if (!tzDate.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _zoned(
      id: id,
      title: title,
      body: body,
      when: tzDate,
      details: _simpleDetails(
        kPrayerChannelId,
        'مواقيت الصلاة (صوت افتراضي)',
        'تنبيه قبل دخول وقت الصلاة',
        body,
      ),
      kind: NotificationKind.pre,
    );
  }

  // ── Daily azkar: repeating zonedSchedule on both platforms ────────────────
  static const _azkarHours = [8, 12, 16, 20, 0, 4];

  Future<void> scheduleDailyAzkar(List<String> azkarList) async {
    await _ensureInit();
    await cancelAzkar();
    final now = tz.TZDateTime.now(tz.local);
    for (int i = 0; i < _azkarHours.length; i++) {
      final body = azkarList[i % azkarList.length];
      var at = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        _azkarHours[i],
      );
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      await _zoned(
        id: kAzkarIdBase + i,
        title: 'الأذكار',
        body: body,
        when: at,
        details: _simpleDetails(
          kAzkarChannelId,
          'الأذكار',
          'إشعارات الأذكار اليومية',
          body,
        ),
        kind: NotificationKind.azkar,
        match: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelAzkar() async {
    for (int i = 0; i < kAzkarSlots; i++) {
      await _plugin.cancel(id: kAzkarIdBase + i);
    }
  }

  // ── Weekly Friday reminders: repeating zonedSchedule on both platforms ────
  Future<void> scheduleFridayAzkar() async {
    await _ensureInit();
    await cancelFriday();

    final now = tz.TZDateTime.now(tz.local);
    var day = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);
    while (day.weekday != DateTime.friday || !day.isAfter(now)) {
      day = day.add(const Duration(days: 1));
    }

    const salahBody =
        'اللَّهمَّ صلِّ على محمَّدٍ وعلى آلِ محمَّدٍ كما صلَّيتَ على إبراهيمَ';
    const kahfBody =
        'لا تنسَ قراءة سورة الكهف — (مَن قرأَ سورةَ الكَهْفِ في يومِ الجمعةِ سَطعَ لَهُ نورٌ)';

    NotificationDetails details(String body) => _simpleDetails(
      kFridayChannelId,
      'أذكار الجمعة',
      'تذكيرات يوم الجمعة',
      body,
    );

    await _zoned(
      id: kFridayIds[0],
      title: 'الصلاة على النبي ﷺ',
      body: salahBody,
      when: day,
      details: details(salahBody),
      kind: NotificationKind.friday,
      match: DateTimeComponents.dayOfWeekAndTime,
    );
    await _zoned(
      id: kFridayIds[1],
      title: 'تذكير سورة الكهف',
      body: kahfBody,
      when: day.add(const Duration(minutes: 5)),
      details: details(kahfBody),
      kind: NotificationKind.kahf,
      match: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> cancelFriday() async {
    for (final id in kFridayIds) {
      await _plugin.cancel(id: id);
    }
  }

  // ── Wird / Ramadan reminders ──────────────────────────────────────────────

  NotificationDetails _worshipDetails(String body) => _simpleDetails(
    kWorshipChannelId,
    'الورد ورمضان',
    'تذكير بالورد اليومي وبصلاة التراويح',
    body,
  );

  /// One reminder at [when]; past times are ignored.
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required NotificationKind kind,
  }) async {
    await _ensureInit();
    final at = tz.TZDateTime.from(when, tz.local);
    if (!at.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _zoned(
      id: id,
      title: title,
      body: body,
      when: at,
      details: _worshipDetails(body),
      kind: kind,
    );
  }

  /// Shows a reminder now (developer preview of the real notifications).
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required NotificationKind kind,
  }) async {
    await _ensureInit();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _worshipDetails(body),
      payload: NotificationPayload(
        kind: kind,
        title: title,
        body: body,
      ).encode(),
    );
  }

  // ── Pending / cancel helpers ───────────────────────────────────────────────
  Future<List<int>> pendingIds() async {
    await _ensureInit();
    return (await _plugin.pendingNotificationRequests())
        .map((e) => e.id)
        .toList();
  }

  Future<void> cancelById(int id) async => _plugin.cancel(id: id);

  Future<void> cancelAllNotifications() async => _plugin.cancelAll();

  // ── Private ────────────────────────────────────────────────────────────────
  Future<void> _ensureInit() async {
    if (!_initialized) await initNotification();
  }
}
