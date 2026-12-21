// Pure model of "will my prayer alarms actually fire?".
//
// evaluateAlarmHealth is a pure function of an AlarmHealthSnapshot; the
// platform probing lives in alarm_health_service.dart.

/// A condition that can make prayer alarms late or silent.
enum AlarmRisk {
  notificationsDenied,
  exactAlarmDenied,
  backgroundRestricted,
  batteryOptimized,
  restrictedBucket,
  channelBlocked,
  channelLowered,
  iosTimeSensitiveOff,
  iosBackgroundRefreshOff,
  workerStale,
  horizonShort,
}

/// What the button on a warning does.
enum AlarmAction {
  openAppNotificationSettings,
  openExactAlarmSettings,
  requestBatteryExemption,
  openChannelSettings,
  openBatterySettings,
  openAppBatterySettings,
  openAppSettings,
  none,
}

extension AlarmRiskInfo on AlarmRisk {
  /// Critical risks mean alarms will not fire (or not at the right time).
  bool get isCritical => switch (this) {
    AlarmRisk.notificationsDenied ||
    AlarmRisk.channelBlocked ||
    AlarmRisk.exactAlarmDenied ||
    // The system stops (or may stop) the background service and alarms.
    AlarmRisk.backgroundRestricted ||
    AlarmRisk.batteryOptimized => true,
    _ => false,
  };

  String get title => switch (this) {
    AlarmRisk.notificationsDenied => 'الإشعارات غير مسموح بها',
    AlarmRisk.exactAlarmDenied => 'المنبّهات الدقيقة غير مسموح بها',
    AlarmRisk.backgroundRestricted => 'استخدام البطارية للتطبيق "مقيّد"',
    AlarmRisk.batteryOptimized => 'توفير البطارية قد يمنع التنبيهات',
    AlarmRisk.restrictedBucket => 'النظام قيّد التطبيق في الخلفية',
    AlarmRisk.channelBlocked => 'قناة الأذان مغلقة',
    AlarmRisk.channelLowered => 'أهمية قناة الأذان منخفضة',
    AlarmRisk.iosTimeSensitiveOff => 'الإشعارات الفورية غير مفعّلة',
    AlarmRisk.iosBackgroundRefreshOff => 'تحديث التطبيق في الخلفية متوقف',
    AlarmRisk.workerStale => 'الخدمة الخلفية لم تعمل منذ فترة',
    AlarmRisk.horizonShort => 'تنبيهات الصلاة على وشك النفاد',
  };

  String get body => switch (this) {
    AlarmRisk.notificationsDenied =>
      'فعّل إشعارات التطبيق ليصلك تنبيه الصلاة والأذكار.',
    AlarmRisk.exactAlarmDenied =>
      'اسمح بالمنبّهات والتذكيرات ليصل التنبيه في الدقيقة المحددة بدل التأخر.',
    AlarmRisk.backgroundRestricted =>
      'النظام يوقف التطبيق في الخلفية فلن تصل تنبيهات الصلاة. اختر "غير مقيّد" من إعدادات بطارية التطبيق.',
    AlarmRisk.batteryOptimized =>
      'اسمح للتطبيق بالعمل في الخلفية دون قيود البطارية حتى لا يوقف النظام التنبيهات.',
    AlarmRisk.restrictedBucket =>
      'ضع البطارية على "غير مقيّد" للتطبيق من إعدادات النظام.',
    AlarmRisk.channelBlocked => 'أعد تفعيل قناة "الأذان" من إعدادات الإشعارات.',
    AlarmRisk.channelLowered =>
      'اجعل أهمية قناة "الأذان" عالية ليظهر التنبيه ويصدر الصوت.',
    AlarmRisk.iosTimeSensitiveOff =>
      'فعّل "الإشعارات الفورية" ليصل التنبيه حتى في وضع التركيز.',
    AlarmRisk.iosBackgroundRefreshOff =>
      'فعّل تحديث التطبيق في الخلفية ليُجدَّد جدول التنبيهات تلقائيًا.',
    AlarmRisk.workerStale =>
      'افتح التطبيق من وقت لآخر، وراجع إعدادات توفير الطاقة والتشغيل التلقائي.',
    AlarmRisk.horizonShort =>
      'افتح التطبيق لتجديد جدول التنبيهات للأيام القادمة.',
  };

  AlarmAction get action => switch (this) {
    AlarmRisk.notificationsDenied => AlarmAction.openAppNotificationSettings,
    AlarmRisk.exactAlarmDenied => AlarmAction.openExactAlarmSettings,
    AlarmRisk.backgroundRestricted ||
    AlarmRisk.restrictedBucket => AlarmAction.openAppBatterySettings,
    AlarmRisk.batteryOptimized => AlarmAction.requestBatteryExemption,
    AlarmRisk.channelBlocked ||
    AlarmRisk.channelLowered => AlarmAction.openChannelSettings,
    AlarmRisk.iosTimeSensitiveOff ||
    AlarmRisk.iosBackgroundRefreshOff => AlarmAction.openAppSettings,
    AlarmRisk.workerStale => AlarmAction.openBatterySettings,
    AlarmRisk.horizonShort => AlarmAction.none,
  };

  String get actionLabel => switch (action) {
    AlarmAction.openAppNotificationSettings => 'فتح إعدادات الإشعارات',
    AlarmAction.openExactAlarmSettings => 'السماح بالمنبّهات',
    AlarmAction.requestBatteryExemption => 'استثناء من توفير البطارية',
    AlarmAction.openChannelSettings => 'فتح إعدادات القناة',
    AlarmAction.openBatterySettings => 'إعدادات البطارية',
    AlarmAction.openAppBatterySettings => 'جعله غير مقيّد',
    AlarmAction.openAppSettings => 'فتح الإعدادات',
    AlarmAction.none => '',
  };
}

/// Android standby bucket constants (`UsageStatsManager.STANDBY_BUCKET_*`).
const int kStandbyBucketRare = 40;
const int kStandbyBucketRestricted = 45;

/// Importance values as in `android.app.NotificationManager.IMPORTANCE_*`.
const int kImportanceNone = 0;
const int kImportanceHigh = 4;

/// Everything the evaluator needs. `null` means "unknown / could not be
/// read" and never raises a warning by itself.
class AlarmHealthSnapshot {
  final bool isAndroid;
  final bool isIos;

  /// True when at least one prayer/azkar/Friday alert is switched on.
  final bool alertsEnabled;

  final bool? notificationsGranted;
  final bool? exactAlarmAllowed;
  final bool? batteryOptimizationIgnored;

  /// Battery usage set to "Restricted" (`isBackgroundRestricted`).
  final bool? backgroundRestricted;
  final int? standbyBucket;

  /// Android importance of the channel in use (azan or default sound).
  final int? channelImportance;

  final bool? iosTimeSensitiveEnabled;

  /// iOS Background App Refresh: `available`, `denied` or `restricted`.
  final String? iosBackgroundRefresh;

  final DateTime? lastScheduleAt;
  final DateTime? firstScheduleAt;
  final DateTime? lastWorkerRunAt;
  final DateTime? lastRefreshAt;
  final DateTime? scheduledThrough;

  const AlarmHealthSnapshot({
    this.isAndroid = false,
    this.isIos = false,
    this.alertsEnabled = true,
    this.notificationsGranted,
    this.exactAlarmAllowed,
    this.batteryOptimizationIgnored,
    this.backgroundRestricted,
    this.standbyBucket,
    this.channelImportance,
    this.iosTimeSensitiveEnabled,
    this.iosBackgroundRefresh,
    this.lastScheduleAt,
    this.firstScheduleAt,
    this.lastWorkerRunAt,
    this.lastRefreshAt,
    this.scheduledThrough,
  });
}

/// The background worker should run daily; beyond this it is considered dead.
const Duration kWorkerStaleAfter = Duration(hours: 36);

/// Warn when fewer than this many scheduled days remain.
const Duration kMinHorizon = Duration(days: 2);

/// Risks for [s] at [now], most severe first. Empty when no alert is enabled.
List<AlarmRisk> evaluateAlarmHealth(AlarmHealthSnapshot s, DateTime now) {
  if (!s.alertsEnabled) return const [];
  final out = <AlarmRisk>[];

  if (s.notificationsGranted == false) out.add(AlarmRisk.notificationsDenied);

  if (s.isAndroid) {
    final imp = s.channelImportance;
    if (imp != null && imp == kImportanceNone) {
      out.add(AlarmRisk.channelBlocked);
    }
    if (s.exactAlarmAllowed == false) out.add(AlarmRisk.exactAlarmDenied);
    if (imp != null && imp > kImportanceNone && imp < kImportanceHigh) {
      out.add(AlarmRisk.channelLowered);
    }
    if (s.backgroundRestricted == true) {
      out.add(AlarmRisk.backgroundRestricted);
    } else if (s.standbyBucket != null &&
        s.standbyBucket! >= kStandbyBucketRestricted) {
      out.add(AlarmRisk.restrictedBucket);
    }
    if (s.batteryOptimizationIgnored == false) {
      out.add(AlarmRisk.batteryOptimized);
    }
    // Worker health: it should have run within 36 h of the first schedule.
    final ref = s.lastWorkerRunAt ?? s.firstScheduleAt;
    if (ref != null && now.difference(ref) > kWorkerStaleAfter) {
      out.add(AlarmRisk.workerStale);
    }
  }

  if (s.isIos) {
    if (s.notificationsGranted == true && s.iosTimeSensitiveEnabled == false) {
      out.add(AlarmRisk.iosTimeSensitiveOff);
    }
    final bg = s.iosBackgroundRefresh;
    if (bg == 'denied' || bg == 'restricted') {
      out.add(AlarmRisk.iosBackgroundRefreshOff);
    }
  }

  final through = s.scheduledThrough;
  if (through != null && through.difference(now) < kMinHorizon) {
    out.add(AlarmRisk.horizonShort);
  }

  // Critical first, keeping detection order within each group.
  return [
    ...out.where((r) => r.isCritical),
    ...out.where((r) => !r.isCritical),
  ];
}

/// Stable identity of a set of risks, used to remember a dismissal.
String alarmRiskSignature(Iterable<AlarmRisk> risks) =>
    (risks.map((r) => r.name).toList()..sort()).join(',');

/// Whether the dismissible Home card should be visible. A dismissal holds
/// for [snooze] and only for the same set of risks; critical risks that were
/// not dismissed show immediately.
bool shouldShowHomeWarning({
  required List<AlarmRisk> risks,
  required String? dismissedSignature,
  required DateTime? dismissedAt,
  required DateTime now,
  Duration snooze = const Duration(days: 3),
}) {
  if (risks.isEmpty) return false;
  if (dismissedSignature == null || dismissedAt == null) return true;
  if (dismissedSignature != alarmRiskSignature(risks)) return true;
  return now.difference(dismissedAt) > snooze;
}

/// Manufacturers whose battery managers are known to kill background apps.
const Set<String> kAggressiveOems = {
  'xiaomi',
  'redmi',
  'poco',
  'huawei',
  'honor',
  'oppo',
  'realme',
  'oneplus',
  'vivo',
  'iqoo',
  'samsung',
  'tecno',
  'infinix',
  'itel',
  'meizu',
  'asus',
};

bool isAggressiveOem(String? manufacturer) =>
    manufacturer != null &&
    kAggressiveOems.contains(manufacturer.trim().toLowerCase());

/// Arabic, vendor-specific wording for the autostart / protected-apps tip.
String oemTipText(String? manufacturer) {
  final m = (manufacturer ?? '').trim().toLowerCase();
  const tail =
      '\n\nبدون هذا الإعداد قد يوقف النظام التطبيق فلا تصل تنبيهات الصلاة.';
  if (m == 'xiaomi' || m == 'redmi' || m == 'poco') {
    return 'في أجهزة شاومي: افتح الأمان > الأذونات > التشغيل التلقائي وفعّله '
        'للتطبيق، ثم من إعدادات التطبيق > توفير الطاقة اختر "بلا قيود".$tail';
  }
  if (m == 'huawei' || m == 'honor') {
    return 'في هواوي/هونر: افتح إدارة الهاتف > تشغيل التطبيقات، أوقف "الإدارة '
        'التلقائية" للتطبيق وفعّل التشغيل التلقائي والتشغيل في الخلفية '
        '(التطبيقات المحمية).$tail';
  }
  if (m == 'oppo' || m == 'realme' || m == 'oneplus') {
    return 'في أوبو/ريلمي/وان بلس: افتح الإعدادات > البطارية > استخدام البطارية '
        'للتطبيق، فعّل "السماح بالتشغيل التلقائي" و"السماح بالنشاط في الخلفية".$tail';
  }
  if (m == 'vivo' || m == 'iqoo') {
    return 'في فيفو: افتح الإعدادات > البطارية > استهلاك الطاقة في الخلفية، '
        'اسمح للتطبيق، وفعّل التشغيل التلقائي من إدارة التطبيقات.$tail';
  }
  if (m == 'samsung') {
    return 'في سامسونج: افتح الإعدادات > العناية بالجهاز > البطارية > حدود '
        'استخدام الخلفية، واحذف التطبيق من "التطبيقات النائمة" و"النائمة '
        'العميقة".$tail';
  }
  return 'افتح إعدادات البطارية للتطبيق واسمح له بالعمل في الخلفية دون قيود '
      'وفعّل التشغيل التلقائي إن وُجد.$tail';
}
