import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/on_boarding_cubit.dart';

/// Swipeable artwork; the current page is fully opaque.
class OnBoardingImages extends StatelessWidget {
  const OnBoardingImages({super.key, required this.controller});

  final PageController controller;

  @override
  Widget build(BuildContext context) {
    final cubit = OnBoardingCubit.get(context);
    final items = OnBoardingCubit.items;
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.min(300.radius, math.min(c.maxWidth, c.maxHeight));
        final cache = context.cacheExtent(size);
        return PageView.builder(
          controller: controller,
          onPageChanged: cubit.onPageChanged,
          itemCount: items.length,
          itemBuilder: (context, index) => Center(
            child: BlocSelector<OnBoardingCubit, OnBoardingState, bool>(
              selector: (s) => s.selectedPage == index,
              builder: (context, selected) => AnimatedOpacity(
                opacity: selected ? 1.0 : 0.6,
                duration: const Duration(milliseconds: 300),
                child: Image.asset(
                  "assets/images/${items[index].image}",
                  width: size,
                  height: size,
                  cacheWidth: cache,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
