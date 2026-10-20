import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../../core/services/share/share_service.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_string.dart';
import '../../../../../core/utils/functions/responsive.dart';
import 'settings_card.dart';
import 'settings_tiles.dart';

/// App name and version.
class AboutSection extends StatefulWidget {
  const AboutSection({super.key});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  // Created once, not on every rebuild.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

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
            // const SettingsDivider(),
            // FutureBuilder<PackageInfo>(
            //   future: _info,
            //   builder: (context, snapshot) => SettingsTile(
            //     icon: Icons.verified_rounded,
            //     iconColor: const Color(0xFF6366F1),
            //     title: 'الإصدار',
            //     subtitle: snapshot.data?.version ?? '...',
            //   ),
            // ),
          ],
        ),
      ],
    );
  }
}
