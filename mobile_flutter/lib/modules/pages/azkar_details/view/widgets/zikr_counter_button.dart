import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/azkar_details_cubit.dart';

/// Round tap-to-count button. Rebuilds only when its own counter changes.
class ZikrCounterButton extends StatelessWidget {
  const ZikrCounterButton({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final cubit = AzkarDetailsCubit.get(context);
    final size = 85.radius;
    return RepaintBoundary(
      child: InkWell(
        onTap: () => cubit.increase(index),
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.5),
                AppColors.primary,
              ],
            ),
            boxShadow: const [
              BoxShadow(
                blurRadius: 4,
                spreadRadius: 2,
                color: Colors.grey,
                offset: Offset(1, 3),
              ),
            ],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: BlocSelector<AzkarDetailsCubit, AzkarDetailsState, int>(
              selector: (s) => s.counters[index],
              builder: (context, count) => FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  convertToArabic(count.toString()),
                  style: TextStyle(
                    fontSize: 28.fontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
