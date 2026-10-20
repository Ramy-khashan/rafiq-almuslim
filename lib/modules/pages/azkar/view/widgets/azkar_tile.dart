import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// One azkar category; alternates card / primary colours.
class AzkarTile extends StatelessWidget {
  const AzkarTile({
    super.key,
    required this.index,
    required this.id,
    required this.title,
    this.maxLines,
  });

  final int index;
  final int id;
  final String title;

  /// Limit for fixed-height grid cells; null in the list.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final isEven = index % 2 == 0;
    final dark = context.isDarkTheme;
    final palette = context.palette;
    final radius = BorderRadius.circular(18.radius);
    final badge = 42.radius;
    return Container(
          margin: EdgeInsets.only(bottom: 10.height),
          decoration: BoxDecoration(
            color: isEven ? palette.card : AppColors.primary,
            borderRadius: radius,
            border: dark && isEven
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.12))
                : null,
            boxShadow: [
              BoxShadow(
                color: isEven
                    ? Colors.black.withValues(alpha: dark ? 0.15 : 0.05)
                    : AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: () => RouterHandler.navigate(
                context,
                AppRouterKeys.azkarDetails,
                extra: AzkarDetailsArgs(id: id, title: title),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 14.width,
                  vertical: 14.height,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: isEven
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.7),
                      size: 16.radius,
                    ),
                    SizedBox(width: 12.width),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.right,
                        maxLines: maxLines,
                        overflow: maxLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: AppTextStyles.azkarTitle(
                          context,
                          color: isEven ? palette.text : Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.width),
                    Container(
                      width: badge,
                      height: badge,
                      decoration: BoxDecoration(
                        color: isEven
                            ? palette.primaryBg
                            : Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          convertToArabic(id.toString()),
                          style: AppTextStyles.titleMedium(
                            context,
                            color: isEven ? AppColors.primary : Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        // Stagger only the first screenful; later rows animate immediately.
        .animate(delay: (index * 60).clamp(0, 480).ms)
        .fade(duration: 400.ms)
        .slideX(begin: 0.15, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }
}
