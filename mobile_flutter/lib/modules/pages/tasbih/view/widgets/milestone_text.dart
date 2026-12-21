import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../controller/tasbih_cubit.dart';

/// 33 / 66 / 99 / 100 milestone hint under the button.
class MilestoneText extends StatelessWidget {
  const MilestoneText({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<TasbihCubit, int>((c) => c.tasbih);
    return Text(
      TasbihCubit.milestoneText(count),
      textAlign: TextAlign.center,
      style: AppTextStyles.tasbihButton(
        context,
        color: context.palette.textSub,
      ),
    );
  }
}
