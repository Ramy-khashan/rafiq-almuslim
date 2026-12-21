import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show BuildContext, ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../config/app_controller/app_controller_cubit.dart';
import '../../../../core/services/notification/notification_services.dart';
import '../../../../core/services/prayer/alarm_health_service.dart';
import '../../../../core/services/prayer/azan_settings.dart';
import '../../../../core/services/prayer/prayer_location.dart';
import '../../../../core/services/prayer/prayer_scheduler.dart';
import '../../../../core/services/prayer/prayer_times_repository.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';

part 'settings_state.dart';
part 'mixins/settings_runner_mixin.dart';
part 'mixins/alarm_health_mixin.dart';
part 'mixins/notification_toggles_mixin.dart';
part 'mixins/azan_options_mixin.dart';
part 'mixins/settings_theme_mixin.dart';

/// A failure with an Arabic message that is safe to show to the user.
class SettingsException implements Exception {
  final String message;
  const SettingsException(this.message);
  @override
  String toString() => message;
}

/// Settings tab. The logic is split into mixins:
/// * [SettingsRunnerMixin] - busy flag, error mapping, rescheduling;
/// * [AlarmHealthMixin] - battery exemption prompt and alarm health refresh;
/// * [NotificationTogglesMixin] - prayer / azkar / Friday / azan toggles;
/// * [SettingsThemeMixin] - light / dark / system theme.
class SettingsCubit extends SafeCubit<SettingsState>
    with
        SettingsRunnerMixin,
        AlarmHealthMixin,
        NotificationTogglesMixin,
        AzanOptionsMixin,
        SettingsThemeMixin {
  SettingsCubit() : super(const SettingsState());

  static SettingsCubit getInstance(BuildContext context) =>
      BlocProvider.of<SettingsCubit>(context);

  /// (Re)reads every setting from storage.
  @override
  void load() {
    final azan = AzanSettings.read();
    emit(
      state.copyWith(
        prayers: List.unmodifiable(readPrayerFlags()),
        azkar: PreferenceUtils.getBool(StorageKey.azkarNotification),
        fridayAzkar: PreferenceUtils.getBool(
          StorageKey.fridayAzkarNotification,
        ),
        azanSound: azan.sound,
        azanVoice: azan.voice,
        fajrVoice: azan.fajrVoice,
        azanVolume: azan.volume,
        preAlert: azan.preAlert,
        preMinutes: azan.preMinutes,
        preVoice: azan.preVoice,
      ),
    );
  }

  /// Kept for call-site compatibility.
  void getIsActiveNotification() => load();
}
