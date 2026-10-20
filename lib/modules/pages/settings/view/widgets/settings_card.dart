import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Group header: small icon badge + title.
class SettingsGroupHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const SettingsGroupHeader({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.radius),
          decoration: BoxDecoration(
            color: palette.primaryBg,
            borderRadius: BorderRadius.circular(8.radius),
          ),
          child: Icon(icon, size: 16.radius, color: AppColors.primary),
        ),
        SizedBox(width: 10.width),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.head,
              fontSize: 15.fontSize,
              fontWeight: FontWeight.w700,
              color: palette.text,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}

/// Rounded card holding a group of tiles.
class SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const SettingsCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    return Container(
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: dark ? 0.12 : 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: dark
                ? Colors.black.withValues(alpha: 0.15)
                : AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.08 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // Own Material so ListTile ink splashes paint above the card colour.
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(20.radius),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

/// Hairline between tiles, indented past the leading badge.
class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(height: 1, indent: 60.width);
}
