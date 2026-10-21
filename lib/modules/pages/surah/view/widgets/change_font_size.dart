import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/core/utils/constant/app_fonts.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/surah_cubit.dart';

/// Floating display-options panel: translation, tafseer and font size.
class ChangeFontShape extends StatelessWidget {
  const ChangeFontShape({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahCubit, SurahState>(
      buildWhen: (p, c) =>
          p.showFontPanel != c.showFontPanel ||
          p.fontSize != c.fontSize ||
          p.showEnglish != c.showEnglish ||
          p.showTafseer != c.showTafseer,
      builder: (context, state) {
        if (!state.showFontPanel) return const SizedBox.shrink();
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            // Taps inside the panel must not close it.
            child: GestureDetector(
              onTap: () {},
              child: _Panel(state: state),
            ),
          ),
        );
      },
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.state});

  final SurahState state;

  @override
  Widget build(BuildContext context) {
    final cubit = SurahCubit.get(context);
    final palette = context.palette;
    final label = TextStyle(
      fontSize: 21.fontSize,
      fontWeight: FontWeight.w500,
      fontFamily: AppFonts.kitab,
      color: palette.text,
    );
    return Container(
      margin: EdgeInsets.all(15.width),
      padding: EdgeInsets.all(8.width),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: context.isDarkTheme ? 0.5 : 0.25,
            ),
            blurRadius: 5,
            spreadRadius: 2,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CheckRow(
              value: state.showEnglish,
              label: "اللغة الإنجليزية",
              style: label,
              onChanged: cubit.setShowEnglish,
            ),
            SizedBox(height: 10.height),
            _CheckRow(
              value: state.showTafseer,
              label: "التفسير ( التفسير الميسر )",
              style: label,
              onChanged: cubit.setShowTafseer,
            ),
            SizedBox(height: 10.height),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 15.width),
              child: Text(
                "تغيير حجم الخط",
                style: TextStyle(
                  fontSize: 16.fontSize,
                  fontWeight: FontWeight.bold,
                  color: palette.text,
                ),
              ),
            ),
            Slider.adaptive(
              min: SurahDisplayMixin.minFontSize,
              max: SurahDisplayMixin.maxFontSize,
              value: state.fontSize,
              onChanged: cubit.changeSize,
              label: state.fontSize.toStringAsFixed(0),
              activeColor: AppColors.primary.withValues(alpha: 0.7),
              thumbColor: AppColors.primary,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: InkWell(
                onTap: () => cubit.setFontPanelVisible(false),
                borderRadius: BorderRadius.circular(5.radius),
                child: Text(
                  "إلغاء",
                  style: TextStyle(
                  
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primary,
                    fontSize: 20.fontSize,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.value,
    required this.label,
    required this.style,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final TextStyle style;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CupertinoCheckbox(
          value: value,
          onChanged: (v) => onChanged(v ?? false),
          activeColor: AppColors.secondary,
        ),
        Flexible(child: Text(label, style: style)),
      ],
    );
  }
}
