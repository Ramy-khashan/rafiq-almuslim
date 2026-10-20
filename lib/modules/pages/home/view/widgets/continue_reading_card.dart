import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../mixins/last_read_mixin.dart';
import 'section_title.dart';

/// "Continue reading" entry: reopens the mushaf at the last-read page.
class ContinueReadingCard extends StatefulWidget {
  const ContinueReadingCard({super.key});

  @override
  State<ContinueReadingCard> createState() => _ContinueReadingCardState();
}

class _ContinueReadingCardState extends State<ContinueReadingCard>
    with LastReadMixin {
  @override
  Widget build(BuildContext context) {
    final page = lastReadPage;
    if (page <= 0) return const SizedBox.shrink();
    final palette = context.palette;
    final radius = BorderRadius.circular(16.radius);
    return Padding(
      padding: context.contentPadding(top: 12.height, maxWidth: kHomeMaxWidth),
      child: Material(
        color: palette.card,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: openLastRead,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16.width,
              vertical: 14.height,
            ),
            child: Row(
              children: [
                Container(
                  width: 42.radius,
                  height: 42.radius,
                  decoration: BoxDecoration(
                    color: palette.primaryBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.primary,
                    size: 24.radius,
                  ),
                ),
                SizedBox(width: 12.width),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'متابعة القراءة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineLarge(
                          context,
                          color: palette.text,
                        ),
                      ),
                      Text(
                        'صفحة ${convertToArabic(page.toString())}',
                        style: AppTextStyles.bodySmall(
                          context,
                          color: palette.textSub,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16.radius,
                  color: palette.textSub,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
