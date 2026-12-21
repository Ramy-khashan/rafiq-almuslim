import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/tasbih_cubit.dart';

/// Gradient panel with the count and the 100-cycle progress.
class TasbihCounterPanel extends StatelessWidget {
  const TasbihCounterPanel({super.key, this.rounded = true});

  /// Rounded bottom corners (portrait header style).
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final count = context.select<TasbihCubit, int>((c) => c.tasbih);
    return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            vertical: 32.height,
            horizontal: 24.width,
          ),
          decoration: BoxDecoration(
            gradient: context.palette.header,
            borderRadius: rounded
                ? BorderRadius.vertical(bottom: Radius.circular(36.radius))
                : BorderRadius.circular(36.radius),
          ),
          child: SafeArea(
            top: rounded,
            bottom: false,
            child: RepaintBoundary(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'عدد التسبيحات',
                    style: AppTextStyles.arabicVerse(
                      context,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 8.height),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: FittedBox(
                      key: ValueKey(count),
                      fit: BoxFit.scaleDown,
                      child: Text(
                        convertToArabic(count.toString()),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 72.fontSize,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.height),
                  _ProgressRing(count: count),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fade(duration: 600.ms)
        .slideY(begin: -0.1, end: 0, duration: 600.ms);
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 120.width,
          height: 8.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4.radius),
            child: LinearProgressIndicator(
              value: (count % 100) / 100.0,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
            ),
          ),
        ),
        SizedBox(height: 6.height),
        Text(
          '${convertToArabic((count % 100).toString())}/${convertToArabic('100')}',
          style: AppTextStyles.settingsGroup(context, color: Colors.white),
        ),
      ],
    );
  }
}
