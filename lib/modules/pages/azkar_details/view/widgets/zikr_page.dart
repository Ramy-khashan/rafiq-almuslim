import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/components/share/share_sheet.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/services/share/share_content.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/azkar_details_cubit.dart';
import 'zikr_counter_button.dart';

/// One zikr: audio button, repeat hint, text, optional translation and the
/// floating counter.
class ZikrPage extends StatelessWidget {
  const ZikrPage({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final cubit = AzkarDetailsCubit.get(context);
    final zikr = cubit.state.azkar[index];
    final palette = context.palette;
    final arabic = zikr.aRABICTEXT == null || zikr.aRABICTEXT == "null"
        ? zikr.text.toString()
        : zikr.aRABICTEXT!;
    return Stack(
      children: [
        SingleChildScrollView(
          padding: context.contentPadding(top: 8.height, bottom: 140.height),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BlocSelector<AzkarDetailsCubit, AzkarDetailsState, bool>(
                    selector: (s) => s.playingIndex == index,
                    builder: (context, playing) => IconButton(
                      tooltip: playing ? 'إيقاف' : 'استماع',
                      onPressed: () => cubit.togglePlay(index),
                      icon: CircleAvatar(
                        radius: 20.radius,
                        child: FaIcon(
                          playing
                              ? FontAwesomeIcons.pause
                              : FontAwesomeIcons.play,
                          size: 16.radius,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      "( قم بتكرار عدد ${convertToArabic(cubit.targetOf(index).toString())} مره )",
                      style: TextStyle(
                        fontSize: 14.fontSize,
                        fontFamily: AppFonts.kitab,

                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        color: palette.text,
                      ),
                    ),
                  ),
                  ShareIconButton(
                    onPressed: () => showShareSheet(
                      context,
                      ShareContent.zikr(text: arabic, category: cubit.title),
                    ),
                  ),
                ],
              ),
              SelectableText(
                arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 25.fontSize,
                  fontFamily: AppFonts.quran,
                  color: palette.text,
                ),
              ),
              SizedBox(height: 13.height),
              BlocSelector<AzkarDetailsCubit, AzkarDetailsState, bool>(
                selector: (s) => s.showEnglish,
                builder: (context, show) => show
                    ? SelectableText(
                        zikr.tRANSLATEDTEXT.toString(),
                        textAlign: TextAlign.left,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 23.fontSize,
                          color: palette.text,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 24.height,
          child: Center(child: ZikrCounterButton(index: index)),
        ),
      ],
    );
  }
}
