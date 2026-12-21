import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/functions/responsive.dart';
import 'settings_card.dart';
import 'settings_tiles.dart';

class DownloadsSection extends StatelessWidget {
  const DownloadsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsGroupHeader(
          icon: PhosphorIconsRegular.cloudArrowDown,
          title: 'المحتوى دون إنترنت',
        ),
        SizedBox(height: 8.height),
        SettingsCard(
          children: [
            NavigationTile(
              icon: PhosphorIconsFill.arrowCircleDown,
              title: 'التنزيلات',
              subtitle: 'القرآن والأذكار والمصحف والأحاديث والتلاوات',
              onTap: () =>
                  RouterHandler.navigate(context, AppRouterKeys.downloads),
            ),
          ],
        ),
      ],
    );
  }
}
