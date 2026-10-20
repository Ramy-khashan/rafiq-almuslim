import 'package:flutter/material.dart';

import '../models/color_model.dart';
import '../utils/constant/app_colors.dart';
import '../utils/functions/responsive.dart';

/// The standard card look: theme card colour, a hairline primary border in
/// dark mode and a soft shadow.
BoxDecoration appCardDecoration(
  BuildContext context, {
  double radius = 16,
  Color? color,
  bool borderInLight = false,
}) {
  final dark = context.isDarkTheme;
  return BoxDecoration(
    color: color ?? context.palette.card,
    borderRadius: BorderRadius.circular(radius.radius),
    border: dark
        ? Border.all(color: AppColors.primary.withValues(alpha: 0.12))
        : borderInLight
        ? Border.all(color: AppColors.primary.withValues(alpha: 0.08))
        : null,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: dark ? 0.15 : 0.04),
        blurRadius: 8,
        offset: const Offset(0, 3),
      ),
    ],
  );
}

/// A tappable card with [appCardDecoration] and an ink splash clipped to it.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 16,
    this.margin,
    this.padding,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius.radius);
    Widget content = padding == null
        ? child
        : Padding(padding: padding!, child: child);
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: r,
        child: InkWell(borderRadius: r, onTap: onTap, child: content),
      );
    }
    return Container(
      margin: margin,
      decoration: appCardDecoration(context, radius: radius, color: color),
      child: content,
    );
  }
}
