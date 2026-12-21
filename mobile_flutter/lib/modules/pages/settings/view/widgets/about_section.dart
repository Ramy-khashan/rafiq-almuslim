import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/services/share/share_service.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_string.dart';
import '../../../../../core/utils/functions/responsive.dart';
import 'settings_card.dart';
import 'settings_tiles.dart';
import 'worship_settings_section.dart';

class AboutSection extends StatefulWidget {
  const AboutSection({super.key});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  int _taps = 0;

  /// Seven taps on the app name show the developer options.
  Future<void> _onTitleTap() async {
    if (DeveloperOptions.unlocked.value) return;
    if (++_taps < 7) return;
    _taps = 0;
    await DeveloperOptions.unlock();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ظهرت خيارات المطوّر في الإعدادات')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsGroupHeader(
          icon: PhosphorIconsRegular.info,
          title: 'حول التطبيق',
        ),
        SizedBox(height: 8.height),
        SettingsCard(
          children: [
            SettingsTile(
              icon: PhosphorIconsFill.books,
              iconColor: AppColors.primary,
              title: AppString.appTitle,
              subtitle: 'القرآن الكريم والسنة النبوية',
              onTap: _onTitleTap,
            ),
            const SettingsDivider(),
            const SettingsTile(
              icon: PhosphorIconsFill.bookOpenText,
              iconColor: AppColors.primary,
              title: 'مصادر المحتوى',
              subtitle:
                  'التفاسير: موسوعة Quranpedia • التلاوات للحفظ: EveryAyah',
            ),
            const SettingsDivider(),
            Builder(
              builder: (tile) => SettingsTile(
                icon: PhosphorIconsRegular.shareNetwork,
                iconColor: AppColors.secondaryDark,
                title: 'شارك التطبيق',
                subtitle: 'الدال على الخير كفاعله',
                onTap: () => ShareService.shareApp(tile),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
