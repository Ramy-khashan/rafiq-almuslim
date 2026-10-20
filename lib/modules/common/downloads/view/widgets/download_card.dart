import 'package:flutter/material.dart';

import '../../../../../core/components/app_card.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Section heading on the Downloads screen.
class DownloadSection extends StatelessWidget {
  final String title;
  const DownloadSection(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(4.width, 8.height, 4.width, 8.height),
    child: Text(
      title,
      style: AppTextStyles.titleMedium(context, color: AppColors.primary),
    ),
  );
}

/// Card wrapper for a download row.
class DownloadCard extends StatelessWidget {
  final Widget child;
  const DownloadCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(bottom: 8.height),
    decoration: appCardDecoration(context),
    // Own Material so ListTile ink splashes paint above the card colour.
    child: Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(16.radius),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

/// Round icon badge used as a row leading.
class DownloadIconBadge extends StatelessWidget {
  final IconData icon;
  const DownloadIconBadge(this.icon, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 42.radius,
    height: 42.radius,
    decoration: BoxDecoration(
      color: context.palette.primaryBg,
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: AppColors.primary, size: 22.radius),
  );
}
