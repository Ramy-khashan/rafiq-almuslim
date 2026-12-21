import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Section heading with the primary->gold accent bar.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
          padding: context.contentPadding(
            top: 16.height,
            bottom: 12.height,
            maxWidth: kHomeMaxWidth,
          ),
          child: Row(
            children: [
              Container(
                width: 4.width,
                height: 26.height,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(2.radius),
                ),
              ),
              SizedBox(width: 10.width),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headlineLarge(
                    context,
                    color: context.palette.text,
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fade(duration: 500.ms, delay: 250.ms)
        .slideX(begin: 0.2, end: 0, duration: 500.ms, delay: 250.ms);
  }
}

/// Home content is wider than reading columns so the grid can breathe.
const double kHomeMaxWidth = 960;
