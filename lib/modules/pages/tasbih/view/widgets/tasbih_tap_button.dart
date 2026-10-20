import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/tasbih_cubit.dart';

/// The big round "سبّح" button; shrinks while pressed. Sized to fit the
/// space it is given (up to 220 design px).
class TasbihTapButton extends StatelessWidget {
  const TasbihTapButton({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = TasbihCubit.get(context);
    final pressed = context.select<TasbihCubit, bool>((c) => c.isPressed);
    return LayoutBuilder(
      builder: (context, c) {
        final full = math.min(
          context.isTablet ? 320.radius : 220.radius,
          math.min(c.maxWidth, c.maxHeight) * 0.9,
        );
        final size = pressed ? full * 0.91 : full;
        final icon = full * 0.29;
        return GestureDetector(
              onTapDown: (_) {
                HapticFeedback.lightImpact();
                ctrl.onTapDown();
              },
              onTapUp: (_) => ctrl.onTapUp(),
              onTapCancel: ctrl.onTapCancel,
              child: RepaintBoundary(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeInOut,
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: pressed
                          ? const [AppColors.primaryDark, AppColors.primary]
                          : const [AppColors.primary, AppColors.primaryLight],
                    ),
                    boxShadow: pressed
                        ? const []
                        : [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.5),
                              blurRadius: 30,
                              spreadRadius: 5,
                              offset: const Offset(0, 10),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/prayer.png',
                        color: Colors.white.withValues(alpha: 0.9),
                        width: icon,
                        height: icon,
                        cacheWidth: context.cacheExtent(icon),
                      ),
                      SizedBox(height: 8.height),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'سبّح',
                          style: AppTextStyles.tasbihButton(
                            context,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .animate()
            .fade(duration: 700.ms, delay: 200.ms)
            .scale(
              begin: const Offset(0.6, 0.6),
              end: const Offset(1.0, 1.0),
              duration: 700.ms,
              delay: 200.ms,
              curve: Curves.elasticOut,
            );
      },
    );
  }
}
