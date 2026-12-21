import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/favorite_button.dart';
import '../../../../../core/components/share/share_sheet.dart';
import '../../../../../core/services/favorites/favorites.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/surah_cubit.dart';
import 'tafsir_sheet.dart';
import '../../../../../core/utils/functions/surah_title.dart';

/// What every ayah card shows; computed once per list build.
class AyahDisplayOptions {
  const AyahDisplayOptions({
    required this.fontSize,
    required this.showEnglish,
    required this.showTafseer,
  });

  /// Responsive Arabic font size.
  final double fontSize;
  final bool showEnglish;
  final bool showTafseer;
}

class AyahCard extends StatelessWidget {
  const AyahCard({
    super.key,
    required this.index,
    required this.ayah,
    required this.options,
    required this.onPlay,
    required this.onShare,
  });

  final int index;
  final QuranModel ayah;
  final AyahDisplayOptions options;
  final VoidCallback onPlay;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final palette = context.palette;
    final radius = 16.radius;
    return Container(
      margin: EdgeInsets.only(bottom: 12.height),
      decoration: BoxDecoration(
        gradient: palette.verse,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: dark
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.secondary.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.15 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AyahHeader(
            index: index,
            favorite: () {
              final cubit = SurahCubit.get(context);
              return Favorite(
                kind: FavoriteKind.ayah,
                key: '${cubit.surahNumber}:${index + 1}',
                title:
                    '${surahTitle(cubit.surahName)} - آية ${convertToArabic('${index + 1}')}',
                text: ayah.textAr,
                surah: cubit.surahNumber,
                ayah: index + 1,
              );
            },
            radius: radius,
            onPlay: onPlay,
            onShare: onShare,
            onTafsir: () => showTafsirSheet(
              context,
              surah: SurahCubit.get(context).surahNumber,
              ayah: index + 1,
              ayahText: ayah.textAr,
              surahName: SurahCubit.get(context).surahName,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16.width,
              12.height,
              16.width,
              8.height,
            ),
            child: SelectableText(
              ayah.textAr,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: options.fontSize,
                fontWeight: FontWeight.w500,
                fontFamily: AppFonts.kitab,
                color: palette.text,
                height: 2.0,
              ),
            ),
          ),
          if (options.showTafseer)
            _Extra(
              text: "التفسير (المنتخب):\n${ayah.tafser}",
              selectable: true,
              direction: TextDirection.rtl,
              style: TextStyle(
                fontSize: 18.fontSize,
                fontWeight: FontWeight.w400,
                fontFamily: AppFonts.kitab,

                color: palette.textSub,
                height: 1.8,
              ),
            ),
          if (options.showEnglish)
            _Extra(
              text: ayah.textEn,
              direction: TextDirection.ltr,
              bottom: 12,
              style: TextStyle(
                fontSize: 18.fontSize,
                fontWeight: FontWeight.w400,
                fontFamily: AppFonts.head,
                color: palette.textSub,
                height: 1.6,
              ),
            ),
          if (!options.showTafseer && !options.showEnglish)
            SizedBox(height: 8.height),
        ],
      ),
    );
  }
}

/// Number badge + share / play buttons strip at the top of a card.
class _AyahHeader extends StatelessWidget {
  const _AyahHeader({
    required this.index,
    required this.radius,
    required this.onPlay,
    required this.onShare,
    required this.onTafsir,
    required this.favorite,
  });

  final int index;
  final Favorite Function() favorite;
  final double radius;
  final VoidCallback onPlay;
  final VoidCallback onShare;
  final VoidCallback onTafsir;

  @override
  Widget build(BuildContext context) {
    final badge = 36.radius;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.width, vertical: 8.height),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(
          alpha: context.isDarkTheme ? 0.08 : 0.05,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
      ),
      child: Row(
        children: [
          Container(
            width: badge,
            height: badge,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(10.radius),
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.fontSize,
                ),
              ),
            ),
          ),
          const Spacer(),
          FavoriteButton(favorite: favorite, color: context.palette.primary),
          IconButton(
            tooltip: 'التفسير',
            onPressed: onTafsir,
            icon: Icon(
              PhosphorIconsFill.books,
              color: context.palette.primary,
              size: 22.radius,
            ),
          ),
          ShareIconButton(onPressed: onShare),
          BlocSelector<SurahCubit, SurahState, bool>(
            selector: (s) => s.isPlaying && s.playingAyah == index,
            builder: (context, playing) => Tooltip(
              message: playing ? 'إيقاف الآية' : 'تشغيل الآية',
              child: GestureDetector(
                onTap: onPlay,
                child: Container(
                  width: badge,
                  height: badge,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(
                      alpha: playing ? 0.3 : 0.15,
                    ),
                    borderRadius: BorderRadius.circular(10.radius),
                  ),
                  child: Icon(
                    playing ? PhosphorIconsFill.pause : PhosphorIconsFill.play,
                    color: AppColors.secondary,
                    size: 22.radius,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Divider + tafseer or translation text.
class _Extra extends StatelessWidget {
  const _Extra({
    required this.text,
    required this.style,
    required this.direction,
    this.selectable = false,
    this.bottom = 8,
  });

  final String text;
  final TextStyle style;
  final TextDirection direction;
  final bool selectable;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final align = direction == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(
          height: 1,
          color: context.palette.divider,
          indent: 16.width,
          endIndent: 16.width,
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            16.width,
            8.height,
            16.width,
            bottom.height,
          ),
          child: selectable
              ? SelectableText(
                  text,
                  textAlign: align,
                  textDirection: direction,
                  style: style,
                )
              : Text(
                  text,
                  textAlign: align,
                  textDirection: direction,
                  style: style,
                ),
        ),
      ],
    );
  }
}
