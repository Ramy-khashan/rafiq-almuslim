import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/data/surah_head_data.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// One surah: number badge, Arabic / English names and the revelation badge.
class SurahIndexTile extends StatelessWidget {
  const SurahIndexTile({
    super.key,
    required this.index,
    required this.surah,
    this.animated = true,
    this.onTap,
  });

  final int index;
  final QuranSurahModel surah;
  final bool animated;

  /// Defaults to opening the surah in the text reader.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final palette = context.palette;
    final isMeccan = surah.revelationType == "Meccan";
    final accent = isMeccan ? AppColors.secondary : AppColors.primary;
    final radius = BorderRadius.circular(16.radius);
    final badge = 46.radius;
    final tile = Container(
      margin: EdgeInsets.only(bottom: 10.height),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: radius,
        border: Border.all(
          color: dark
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.divider,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.15 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap:
              onTap ??
              () => RouterHandler.navigate(
                context,
                AppRouterKeys.surah,
                extra: SurahArgs(surahs: SurahHeadData.surahhead, index: index),
              ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 14.width,
              vertical: 12.height,
            ),
            child: Row(
              children: [
                Container(
                  width: badge,
                  height: badge,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(12.radius),
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      convertToArabic((index + 1).toString()),
                      style: AppTextStyles.titleMedium(
                        context,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 14.width),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        surah.nameAr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20.fontSize,
                          fontFamily: AppFonts.kitab,
                          color: palette.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.height),
                      Text(
                        surah.nameEn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.fontSize,
                          fontFamily: AppFonts.head,
                          color: palette.textSub,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.width,
                    vertical: 4.height,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(
                      alpha: dark ? 0.2 : (isMeccan ? 0.12 : 0.1),
                    ),
                    borderRadius: BorderRadius.circular(10.radius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        isMeccan
                            ? "assets/images/meccan.png"
                            : "assets/images/medinan.png",
                        width: 16.radius,
                        height: 16.radius,
                        cacheWidth: context.cacheExtent(16.radius),
                        color: accent,
                      ),
                      SizedBox(width: 4.width),
                      Text(
                        isMeccan ? 'مكية' : 'مدنية',
                        style: TextStyle(
                          fontSize: 11.fontSize,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.width),
                Icon(
                  PhosphorIconsRegular.caretRight,
                  color: palette.textSub,
                  size: 14.radius,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!animated) return tile;
    return tile
        .animate(delay: Duration(milliseconds: (index * 30).clamp(0, 500)))
        .fade(duration: 300.ms)
        .slideX(begin: 0.08, end: 0, duration: 300.ms);
  }
}
