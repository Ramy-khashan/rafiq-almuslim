import 'package:flutter/material.dart';

import '../../../../../core/services/share/share_service.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_string.dart';
import '../../../../../core/utils/functions/responsive.dart';
import 'settings_card.dart';
import 'settings_tiles.dart';

class AboutSection extends StatefulWidget {
  const AboutSection({super.key});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsGroupHeader(
          icon: Icons.info_outline_rounded,
          title: 'حول التطبيق',
        ),
        SizedBox(height: 8.height),
        SettingsCard(
          children: [
            const SettingsTile(
              icon: Icons.menu_book_rounded,
              iconColor: AppColors.primary,
              title: AppString.appTitle,
              subtitle: 'القرآن الكريم والسنة النبوية',
            ),
            const SettingsDivider(),
            Builder(
              builder: (tile) => SettingsTile(
                icon: Icons.share_rounded,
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
