import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/on_boarding_cubit.dart';

/// Title, description, page dots and the next / start button.
class OnBoardingPanel extends StatelessWidget {
  const OnBoardingPanel({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = OnBoardingCubit.items;
    final landscape = context.isLandscape;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: landscape
            ? BorderRadius.circular(36.radius)
            : BorderRadius.vertical(top: Radius.circular(36.radius)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: context.isDarkTheme ? 0.2 : 0.08,
            ),
            blurRadius: 30,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      margin: landscape ? EdgeInsets.all(16.width) : EdgeInsets.zero,
      padding: EdgeInsets.fromLTRB(
        28.width,
        30.height,
        28.width,
        (landscape ? 24 : 40).height + MediaQuery.paddingOf(context).bottom,
      ),
      child: BlocBuilder<OnBoardingCubit, OnBoardingState>(
        builder: (context, state) {
          final page = state.selectedPage;
          final isLast = page == items.length - 1;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44.width,
                height: 4.height,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.radius),
                ),
              ),
              SizedBox(height: 24.height),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: Text(
                  items[page].title,
                  key: ValueKey(page),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headlineMedium(
                    context,
                    color: palette.text,
                  ),
                ),
              ),
              SizedBox(height: 12.height),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: Text(
                  items[page].description,
                  key: ValueKey('desc_$page'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.quranText(
                    context,
                    color: palette.textSub,
                    base: 18,
                    height: 1.7,
                  ),
                ),
              ),
              SizedBox(height: 28.height),
              _Dots(count: items.length, selected: page),
              SizedBox(height: 28.height),
              SizedBox(
                width: double.infinity,
                height: 56.height,
                child: ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.radius),
                    ),
                    elevation: 0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      isLast ? 'ابدأ الآن' : 'التالي',
                      style: AppTextStyles.button(context, color: Colors.white),
                    ),
                  ),
                ),
              ).animate().fade(duration: 400.ms).slideY(begin: 0.2, end: 0),
            ],
          );
        },
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.selected});

  final int count;
  final int selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            margin: EdgeInsets.symmetric(horizontal: 5.width),
            width: (i == selected ? 28 : 8).width,
            height: 8.radius,
            decoration: BoxDecoration(
              color: i == selected ? AppColors.primary : AppColors.divider,
              borderRadius: BorderRadius.circular(4.radius),
            ),
          ),
      ],
    );
  }
}
