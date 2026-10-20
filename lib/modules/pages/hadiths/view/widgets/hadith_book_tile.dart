import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/hadith_models.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import 'book_download_button.dart';

/// One hadith book; alternates card / primary colours.
class HadithBookTile extends StatelessWidget {
  const HadithBookTile({super.key, required this.index, required this.book});

  final int index;
  final HadithsModel book;

  @override
  Widget build(BuildContext context) {
    final isEven = index % 2 == 0;
    final dark = context.isDarkTheme;
    final palette = context.palette;
    final radius = BorderRadius.circular(18.radius);
    final sub = isEven ? palette.textSub : Colors.white70;
    final badge = 42.radius;
    return Container(
          margin: EdgeInsets.only(bottom: 10.height),
          decoration: BoxDecoration(
            color: isEven ? palette.card : AppColors.primary,
            borderRadius: radius,
            border: dark && isEven
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.12))
                : null,
            boxShadow: [
              BoxShadow(
                color: isEven
                    ? Colors.black.withValues(alpha: dark ? 0.15 : 0.05)
                    : AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: () => RouterHandler.navigate(
                context,
                AppRouterKeys.hadithDetails,
                extra: HadithDetailsArgs(name: book.name, slug: book.slug),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.width,
                  vertical: 16.height,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: isEven
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.6),
                      size: 16.radius,
                    ),
                    SizedBox(width: 4.width),
                    BookDownloadButton(
                      slug: book.slug,
                      name: book.name,
                      light: !isEven,
                    ),
                    SizedBox(width: 4.width),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.quranTitle(
                              context,
                              color: isEven ? palette.text : Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.height),
                          Row(
                            children: [
                              Icon(
                                Icons.format_list_numbered_rounded,
                                size: 14.radius,
                                color: sub,
                              ),
                              SizedBox(width: 4.width),
                              Flexible(
                                child: Text(
                                  'عدد الأحاديث: ${convertToArabic(book.total.toString())}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyMedium(
                                    context,
                                    color: sub,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: badge,
                      height: badge,
                      decoration: BoxDecoration(
                        color: isEven
                            ? palette.primaryBg
                            : Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          convertToArabic((index + 1).toString()),
                          style: AppTextStyles.titleMedium(
                            context,
                            color: isEven ? AppColors.primary : Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .animate(delay: (index * 60).ms)
        .fade(duration: 400.ms)
        .slideX(begin: -0.15, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }
}
