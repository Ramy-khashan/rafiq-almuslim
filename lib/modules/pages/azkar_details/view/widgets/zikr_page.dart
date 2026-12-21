import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/components/favorite_button.dart';
import '../../../../../core/components/share/share_sheet.dart';
import '../../../../../core/services/favorites/favorites.dart';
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
                  // Evening wording has no recording of its own.
                  if (zikr.aUDIO?.trim().isNotEmpty ?? false)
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
                      _repeatLabel(cubit.targetOf(index)),
                      style: TextStyle(
                        fontSize: 14.fontSize,
                        fontFamily: AppFonts.kitab,

                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        color: palette.text,
                      ),
                    ),
                  ),
                  FavoriteButton(
                    color: palette.primary,
                    favorite: () => Favorite(
                      kind: FavoriteKind.zikr,
                      key: '${cubit.id}:${zikr.iD ?? index}',
                      title: cubit.title,
                      text: arabic,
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
                  fontFamily: AppFonts.kitab,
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

/// "تُقال مرة واحدة" / "كرّرها ٣ مرات" / "كرّرها ١٠٠ مرة".
String _repeatLabel(int n) {
  if (n <= 1) return '( تُقال مرة واحدة )';
  if (n == 2) return '( كرّرها مرتين )';
  final unit = n >= 3 && n <= 10 ? 'مرات' : 'مرة';
  return '( كرّرها ${convertToArabic('$n')} $unit )';
}
