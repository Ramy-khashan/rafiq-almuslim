part of '../settings_cubit.dart';

/// Prayer, daily-azkar, Friday and azan-sound toggles. Each one persists the
/// value, reschedules the alerts and rolls back when that fails.
mixin NotificationTogglesMixin
    on SafeCubit<SettingsState>, SettingsRunnerMixin, AlarmHealthMixin {
  static const _prayerKeys = [
    StorageKey.azanFajrNotification,
    StorageKey.azanDhuhrNotification,
    StorageKey.azanAsrNotification,
    StorageKey.azanMaghribNotification,
    StorageKey.azanIshaNotification,
  ];

  /// Saved prayer flags, indexed by [PrayerKind].
  List<bool> readPrayerFlags() => [
    for (final key in _prayerKeys) PreferenceUtils.getBool(key),
  ];

  Future<void> _ensureNotificationPermission() async {
    final svc = NotificationService();
    await svc.initNotification();
    if (Platform.isAndroid) {
      await Permission.notification.request();
    }
    if (!await svc.requestPermissions()) {
      throw const SettingsException(
        'لم يتم السماح بالإشعارات. فعّلها من إعدادات الجهاز.',
      );
    }
  }

  /// Asks the OS for a location when none was shared; if refused, alerts
  /// use Cairo ([PrayerScheduler.defaultLocation]).
  Future<void> _ensureLocation() async {
    if (!PrayerScheduler.usesDefaultLocation) return;
    try {
      await PrayerLocation.acquireAndSave();
    } on LocationFailure {
      // Keep going with Cairo; the settings hint explains it.
    }
  }

  /// Persists [value] under [key], applies it via [emitValue] and reschedules;
  /// restores the previous value when rescheduling fails.
  Future<void> _toggle({
    required String key,
    required bool value,
    required bool previous,
    required void Function(bool) emitValue,
    bool refresh = false,
  }) async {
    emitValue(value);
    await PreferenceUtils.setBool(key, value);
    try {
      await applyAll(refresh: refresh);
    } catch (_) {
      emitValue(previous);
      await PreferenceUtils.setBool(key, previous);
      rethrow;
    }
  }

  // ── Prayers: set (not flip) ───────────────────────────────────────────────
  Future<void> setPrayer(PrayerKind kind, bool value) => run(() async {
    if (value) {
      await _ensureNotificationPermission();
      await _ensureLocation();
    }
    await _toggle(
      key: _prayerKeys[kind.index],
      value: value,
      previous: state.prayers[kind.index],
      refresh: value,
      emitValue: (v) {
        final next = [...state.prayers]..[kind.index] = v;
        emit(state.copyWith(prayers: List.unmodifiable(next)));
      },
    );
    if (value) maybePromptBattery();
  });

  // ── Azkar / Friday ────────────────────────────────────────────────────────
  Future<void> setAzkar(bool value) => run(() async {
    if (value) await _ensureNotificationPermission();
    await _toggle(
      key: StorageKey.azkarNotification,
      value: value,
      previous: !value,
      emitValue: (v) => emit(state.copyWith(azkar: v)),
    );
    if (value) maybePromptBattery();
  });

  Future<void> setFridayAzkar(bool value) => run(() async {
    if (value) await _ensureNotificationPermission();
    await _toggle(
      key: StorageKey.fridayAzkarNotification,
      value: value,
      previous: !value,
      emitValue: (v) => emit(state.copyWith(fridayAzkar: v)),
    );
  });

  // ── Azan sound ────────────────────────────────────────────────────────────
  Future<void> setAzanSound(bool value) => run(() async {
    emit(state.copyWith(azanSound: value));
    await PreferenceUtils.setBool(StorageKey.azanSoundEnabled, value);
    await applyAll();
  });
}
