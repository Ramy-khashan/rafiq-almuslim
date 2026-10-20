import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/services/prayer/prayer_scheduler.dart';
import '../../../../../core/services/prayer/prayer_times_repository.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/settings_cubit.dart';
import 'settings_card.dart';
import 'settings_dialogs.dart';
import 'settings_tiles.dart';

class _PrayerTileData {
  final PrayerKind kind;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  const _PrayerTileData(
    this.kind,
    this.icon,
    this.color,
    this.title,
    this.subtitle,
  );
}

const _prayerTiles = [
  _PrayerTileData(
    PrayerKind.fajr,
    Icons.nightlight_round,
    Color(0xFF8B5CF6),
    'صلاة الفجر',
    'تنبيه عند دخول وقت الفجر',
  ),
  _PrayerTileData(
    PrayerKind.dhuhr,
    Icons.wb_sunny_rounded,
    Color(0xFFEF9A2A),
    'صلاة الظهر',
    'تنبيه عند دخول وقت الظهر',
  ),
  _PrayerTileData(
    PrayerKind.asr,
    Icons.wb_cloudy_outlined,
    Color(0xFF0EA5E9),
    'صلاة العصر',
    'تنبيه عند دخول وقت العصر',
  ),
  _PrayerTileData(
    PrayerKind.maghrib,
    Icons.nights_stay_outlined,
    Color(0xFFFF7043),
    'صلاة المغرب',
    'تنبيه عند دخول وقت المغرب',
  ),
  _PrayerTileData(
    PrayerKind.isha,
    Icons.dark_mode_outlined,
    Color(0xFF5C6BC0),
    'صلاة العشاء',
    'تنبيه عند دخول وقت العشاء',
  ),
];

/// Per-prayer alerts, azan sound and calculation method.
class PrayerSettingsSection extends StatelessWidget {
  const PrayerSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = SettingsCubit.getInstance(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsGroupHeader(
              icon: Icons.mosque_outlined,
              title: 'تنبيهات مواقيت الصلاة',
            )
            .animate(delay: 140.ms)
            .fade(duration: 400.ms)
            .slideX(begin: 0.1, end: 0),
        SizedBox(height: 8.height),
        SettingsCard(
              children: [
                for (final t in _prayerTiles) ...[
                  BlocSelector<SettingsCubit, SettingsState, (bool, bool)>(
                    selector: (s) => (s.isPrayerOn(t.kind), !s.busy),
                    builder: (context, v) => ToggleTile(
                      icon: t.icon,
                      iconColor: t.color,
                      title: t.title,
                      subtitle: t.subtitle,
                      value: v.$1,
                      enabled: v.$2,
                      onChanged: (on) => cubit.setPrayer(t.kind, on),
                    ),
                  ),
                  const SettingsDivider(),
                ],
                BlocSelector<SettingsCubit, SettingsState, (bool, bool)>(
                  selector: (s) => (s.azanSound, !s.busy),
                  builder: (context, v) => ToggleTile(
                    icon: Icons.volume_up_rounded,
                    iconColor: AppColors.primary,
                    title: 'صوت الأذان',
                    subtitle: v.$1
                        ? 'تشغيل الأذان عند دخول الوقت'
                        : 'صوت الإشعارات الافتراضي',
                    value: v.$1,
                    enabled: v.$2,
                    onChanged: cubit.setAzanSound,
                  ),
                ),
                // const SettingsDivider(),
                // ValueListenableBuilder<int>(
                //   valueListenable: PrayerScheduler.locationRevision,
                //   builder: (context, _, _) => SettingsTile(
                //     icon: Icons.calculate_outlined,
                //     iconColor: AppColors.primary,
                //     title: 'طريقة الحساب',
                //     subtitle: prayerMethodLabel(),
                //   ),
                // ),
              ],
            )
            .animate(delay: 200.ms)
            .fade(duration: 400.ms)
            .slideY(begin: 0.1, end: 0),
        SizedBox(height: 8.height),
        const _LocationHint(),
      ],
    );
  }
}

class _LocationHint extends StatelessWidget {
  const _LocationHint();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: PrayerScheduler.locationRevision,
      builder: (context, _, _) {
        final cairo = PrayerScheduler.usesDefaultLocation;
        final color = cairo ? AppColors.secondaryDark : context.palette.textSub;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.width),
          child: Row(
            children: [
              Icon(
                cairo
                    ? Icons.location_off_outlined
                    : Icons.info_outline_rounded,
                size: 14.radius,
                color: color,
              ),
              SizedBox(width: 6.width),
              Expanded(
                child: Text(
                  cairo
                      ? 'لم تشارك موقعك، لذلك يتم حساب مواقيت الصلاة حسب مدينة القاهرة. حدّد موقعك من الشاشة الرئيسية.'
                      : 'تنبيهات الصلاة تعتمد على موقعك الجغرافي وتعمل حتى مع إغلاق التطبيق',
                  style: AppTextStyles.settingsSubtitle(context, color: color),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
