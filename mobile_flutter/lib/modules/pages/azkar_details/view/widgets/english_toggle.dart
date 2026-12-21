import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/core/utils/constant/app_fonts.dart';

import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/azkar_details_cubit.dart';

/// "Show English translation" checkbox in the app bar.
class EnglishToggle extends StatelessWidget {
  const EnglishToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = AzkarDetailsCubit.get(context);
    return BlocSelector<AzkarDetailsCubit, AzkarDetailsState, bool>(
      selector: (s) => s.showEnglish,
      builder: (context, show) => Row(
        children: [
          CupertinoCheckbox(
            side: const BorderSide(width: 2),
            value: show,
            activeColor: AppColors.secondary,
            onChanged: (v) => cubit.setShowEnglish(v ?? false),
          ),
          Flexible(
            child: Text(
              "اللغة الإنجليزية",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 21.fontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 5.width),
        ],
      ),
    );
  }
}
