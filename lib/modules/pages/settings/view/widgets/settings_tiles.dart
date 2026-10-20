import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Rounded square icon badge used as a tile leading.
class SettingsIconBadge extends StatelessWidget {
  const SettingsIconBadge({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42.radius,
      height: 42.radius,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12.radius),
      ),
      child: Icon(icon, color: color, size: 21.radius),
    );
  }
}

/// Base tile: badge, title, subtitle and an optional trailing widget.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListTile(
      enabled: enabled,
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16.width,
        vertical: 6.height,
      ),
      minVerticalPadding: 0,
      leading: SettingsIconBadge(icon: icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: AppFonts.kitab,
          fontSize: 15.5.fontSize,
          fontWeight: FontWeight.w700,
          color: palette.text,
        ),
      ),
      subtitle: Padding(
        padding: EdgeInsets.only(top: 2.height),
        child: Text(
          subtitle,
          style: TextStyle(
            fontFamily: AppFonts.kitab,
            fontSize: 12.fontSize,
            fontWeight: FontWeight.w400,
            color: palette.textSub,
          ),
        ),
      ),
      trailing: trailing,
    );
  }
}

/// Tile with a switch.
class ToggleTile extends StatelessWidget {
  const ToggleTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: icon,
      iconColor: iconColor,
      title: title,
      subtitle: subtitle,
      trailing: Switch.adaptive(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeThumbColor: AppColors.primary,
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.white
              : Colors.grey.shade400,
        ),
      ),
    );
  }
}

/// Tile that opens something (chevron trailing).
class NavigationTile extends StatelessWidget {
  const NavigationTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = AppColors.primary,
    this.enabled = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: icon,
      iconColor: iconColor,
      title: title,
      subtitle: subtitle,
      enabled: enabled,
      onTap: onTap,
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16.radius,
        color: context.palette.textSub,
      ),
    );
  }
}
