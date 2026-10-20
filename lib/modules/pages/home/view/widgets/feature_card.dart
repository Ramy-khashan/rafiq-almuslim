import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/home_models.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';

class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.feature,
    required this.index,
    required this.onTap,
  });

  final FeatureModel feature;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final radius = BorderRadius.circular(22.radius);
    return GestureDetector(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.palette.card,
              borderRadius: radius,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: dark ? 0.15 : 0.06),
              ),
              boxShadow: [
                BoxShadow(
                  color: dark
                      ? Colors.black.withValues(alpha: 0.2)
                      : AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ColoredBox(
                      color: context.palette.primaryBg,
                      child: Padding(
                        padding: EdgeInsets.all(20.width),
                        child: LayoutBuilder(
                          builder: (context, c) => Image.asset(
                            "assets/images/${feature.image}",
                            cacheWidth: context.cacheExtent(c.maxWidth),
                            fit: feature.fill ? BoxFit.fill : BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Gold accent line
                  SizedBox(
                    height: 2.height,
                    child: const ColoredBox(color: AppColors.secondary),
                  ),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.width,
                        vertical: 10.height,
                      ),
                      child: Text(
                        feature.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall(
                          context,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate(delay: (index * 80).ms)
        .fade(duration: 400.ms)
        .scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1.0, 1.0),
          duration: 400.ms,
          curve: Curves.easeOutBack,
        );
  }
}
