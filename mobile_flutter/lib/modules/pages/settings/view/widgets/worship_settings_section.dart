import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/services/notification/notification_router.dart';
import '../../../../../core/services/notification/notification_services.dart';
import '../../../../../core/services/worship/islamic_occasions.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../../core/services/worship/ramadan_records.dart';
import '../../../../../core/services/worship/seasonal_icon.dart';
import '../../../../../core/services/worship/worship_reminders.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/storage_key.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/shared_preferance_utils.dart';
import 'settings_card.dart';
import 'settings_tiles.dart';

String _n(int v) => convertToArabic('$v');

/// The daily wird, Ramadan and the Hijri date adjustment.
class WorshipSettingsSection extends StatelessWidget {
  const WorshipSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: RamadanCalendar.revision,
      builder: (context, _, _) {
        final h = RamadanCalendar.hijri();
        final adjust = RamadanCalendar.hijriAdjust;
        final date = HijriCalendar.setLocal(
          'ar',
        ).format(h.hYear, h.hMonth, h.hDay, 'dd MMMM yyyy');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SettingsGroupHeader(
              icon: Icons.auto_stories_outlined,
              title: 'الورد ورمضان',
            ),
            SizedBox(height: 8.height),
            SettingsCard(
              children: [
                SettingsTile(
                  icon: Icons.menu_book_rounded,
                  iconColor: AppColors.primary,
                  title: 'وردي اليومي',
                  subtitle: 'مقدار الورد، الختمة، وتذكير الصبح وبالليل',
                  onTap: () =>
                      RouterHandler.navigate(context, AppRouterKeys.wird),
                ),
                const SettingsDivider(),
                SettingsTile(
                  icon: Icons.nightlight_round,
                  iconColor: AppColors.secondaryDark,
                  title: 'رمضان',
                  subtitle: 'التراويح، ختمة رمضان، والتحديات اليومية',
                  onTap: () =>
                      RouterHandler.navigate(context, AppRouterKeys.ramadan),
                ),
                const SettingsDivider(),
                SettingsTile(
                  icon: Icons.celebration_rounded,
                  iconColor: AppColors.secondaryDark,
                  title: 'المناسبات والأعياد',
                  subtitle:
                      'العيدان، عرفة، العشر من ذي الحجة، عاشوراء ومواعيدها',
                  onTap: () =>
                      RouterHandler.navigate(context, AppRouterKeys.occasions),
                ),
                if (SeasonalIcon.supported) ...[
                  const SettingsDivider(),
                  const _SeasonalIconTile(),
                ],
                const SettingsDivider(),
                SettingsTile(
                  icon: Icons.calendar_month_rounded,
                  iconColor: AppColors.primary,
                  title: 'تعديل التاريخ الهجري',
                  subtitle:
                      '$date${adjust == 0 ? '' : ' (${adjust > 0 ? '+' : '-'}${_n(adjust.abs())} يوم)'}\n'
                      'لو بداية رمضان أو الشهر عندك مختلفة بيوم',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'يوم أقل',
                        onPressed: adjust <= -2
                            ? null
                            : () => _setAdjust(adjust - 1),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      IconButton(
                        tooltip: 'يوم أكثر',
                        onPressed: adjust >= 2
                            ? null
                            : () => _setAdjust(adjust + 1),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static Future<void> _setAdjust(int days) async {
    await RamadanCalendar.setHijriAdjust(days);
    await WorshipReminders.reschedule();
  }
}

class _SeasonalIconTile extends StatefulWidget {
  const _SeasonalIconTile();

  @override
  State<_SeasonalIconTile> createState() => _SeasonalIconTileState();
}

class _SeasonalIconTileState extends State<_SeasonalIconTile> {
  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: SeasonalIcon.enabled,
      activeThumbColor: AppColors.secondaryDark,
      secondary: const SettingsIconBadge(
        icon: Icons.app_shortcut_rounded,
        color: AppColors.secondaryDark,
      ),
      title: const Text('أيقونة رمضان'),
      subtitle: const Text(
        'أيقونة التطبيق تلبس فوانيس في رمضان. بعض الموبايلات بتشيل '
        'اختصار التطبيق من الشاشة الرئيسية لما الأيقونة تتغيّر، فتضيفه تاني من قائمة التطبيقات.',
      ),
      onChanged: (v) async {
        await SeasonalIcon.setEnabled(v);
        if (mounted) setState(() {});
      },
    );
  }
}

/// Developer options: shown in debug builds, or in a release build after
/// tapping the app name 7 times (see [DeveloperOptions.unlocked]).
class DeveloperOptions {
  DeveloperOptions._();

  static final ValueNotifier<bool> unlocked = ValueNotifier(
    kDebugMode || PreferenceUtils.getBool(StorageKey.devUnlocked),
  );

  static Future<void> unlock() async {
    await PreferenceUtils.setBool(StorageKey.devUnlocked, true);
    unlocked.value = true;
  }

  static Future<void> lock() async {
    await PreferenceUtils.setBool(StorageKey.devUnlocked, false);
    await RamadanCalendar.setPreview(enabled: false);
    unlocked.value = kDebugMode;
  }
}

class DeveloperSection extends StatelessWidget {
  const DeveloperSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: DeveloperOptions.unlocked,
      builder: (context, unlocked, _) {
        if (!unlocked) return const SizedBox.shrink();
        return ValueListenableBuilder<int>(
          valueListenable: RamadanCalendar.revision,
          builder: (context, _, _) => _DeveloperCard(),
        );
      },
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  void _toast(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final preview = RamadanCalendar.previewEnabled;
    final day = RamadanCalendar.previewDay;
    final svc = NotificationService();
    return Padding(
      padding: EdgeInsets.only(bottom: 24.height),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SettingsGroupHeader(
            icon: Icons.developer_mode_rounded,
            title: 'خيارات المطوّر',
          ),
          SizedBox(height: 8.height),
          SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.nightlight_round),
                title: const Text('معاينة مناسبة'),
                subtitle: const Text(
                  'يشغّل شكل المناسبة (رمضان، العيد، عرفة…) كأنها النهارده',
                ),
                trailing: DropdownButton<String>(
                  value: RamadanCalendar.previewOccasion,
                  underline: const SizedBox.shrink(),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('بدون')),
                    for (final o in Occasion.enabled)
                      DropdownMenuItem(value: o.name, child: Text(o.label)),
                  ],
                  onChanged: (v) async {
                    await RamadanCalendar.setPreviewOccasion(v ?? '');
                    await WorshipReminders.reschedule();
                  },
                ),
              ),
              if (preview) ...[
                const SettingsDivider(),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.width),
                  child: Row(
                    children: [
                      Text('اليوم ${_n(day)} من رمضان'),
                      Expanded(
                        child: Slider(
                          value: day.toDouble(),
                          min: 1,
                          max: 30,
                          divisions: 29,
                          label: _n(day),
                          activeColor: AppColors.secondaryDark,
                          onChanged: (v) =>
                              RamadanCalendar.setPreview(day: v.round()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SettingsDivider(),
              SettingsTile(
                icon: Icons.notifications_active_outlined,
                iconColor: AppColors.primary,
                title: 'إشعار ورد تجريبي',
                subtitle: 'يظهر دلوقتي، ولمسه يفتح شاشة الورد',
                onTap: () async {
                  final (a, b) = KhatmaService.instance.nextRange;
                  await svc.requestPermissions();
                  await svc.showNow(
                    id: 9990,
                    title: 'وردك من القرآن 📖',
                    body:
                        'وردك اليوم من صفحة ${_n(a)} إلى ${_n(b)}. '
                        '${KhatmaService.encouragementOfDay()}',
                    kind: NotificationKind.wird,
                  );
                },
              ),
              const SettingsDivider(),
              SettingsTile(
                icon: Icons.nightlight_outlined,
                iconColor: AppColors.secondaryDark,
                title: 'إشعار تراويح تجريبي',
                subtitle: 'يظهر دلوقتي، ولمسه يفتح شاشة رمضان',
                onTap: () async {
                  await svc.requestPermissions();
                  await svc.showNow(
                    id: 9991,
                    title: 'صلاة التراويح 🌙',
                    body: WorshipReminders.tarawihBody(
                      RamadanCalendar.day() == 0 ? 1 : RamadanCalendar.day(),
                    ),
                    kind: NotificationKind.tarawih,
                  );
                },
              ),
              const SettingsDivider(),
              if (SeasonalIcon.supported) ...[
                SettingsTile(
                  icon: Icons.app_shortcut_rounded,
                  iconColor: AppColors.secondaryDark,
                  title: 'طبّق أيقونة التطبيق الآن',
                  subtitle:
                      'حسب «أيقونة رمضان» والمعاينة، وارجع للشاشة الرئيسية للموبايل تشوفها',
                  onTap: () async {
                    await SeasonalIcon.sync();
                    if (context.mounted) {
                      _toast(
                        context,
                        'الأيقونة الحالية: ${SeasonalIcon.wanted == 'ramadan' ? 'رمضان' : 'العادية'}',
                      );
                    }
                  },
                ),
                const SettingsDivider(),
              ],
              SettingsTile(
                icon: Icons.restart_alt_rounded,
                iconColor: AppColors.error,
                title: 'مسح بيانات رمضان والورد',
                subtitle: 'الختمات والتراويح والتحديات (للتجربة من الأول)',
                onTap: () async {
                  final year = RamadanCalendar.year();
                  await PreferenceUtils.remove(StorageKey.khatma);
                  await PreferenceUtils.remove(StorageKey.tarawih(year));
                  await PreferenceUtils.remove(
                    StorageKey.ramadanChallenges(year),
                  );
                  await PreferenceUtils.remove(StorageKey.ramadanGreetedYear);
                  KhatmaService.instance.reload();
                  TarawihTracker.instance.revision.value++;
                  RamadanChallenges.instance.revision.value++;
                  if (context.mounted) _toast(context, 'اتمسحت البيانات');
                },
              ),
              if (!kDebugMode) ...[
                const SettingsDivider(),
                SettingsTile(
                  icon: Icons.visibility_off_outlined,
                  iconColor: AppColors.primary,
                  title: 'إخفاء خيارات المطوّر',
                  subtitle: 'وإيقاف معاينة رمضان',
                  onTap: DeveloperOptions.lock,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
