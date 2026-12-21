import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/services/worship/islamic_occasions.dart';
import 'section_title.dart';

String _n(int v) => convertToArabic('$v');

/// Today's wird on the home page: what is left, or done with the streak.
/// In the last month before Ramadan it also counts the days down.
class WirdHomeCard extends StatelessWidget {
  const WirdHomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final khatma = KhatmaService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([khatma.revision, RamadanCalendar.revision]),
      builder: (context, _) {
        final palette = context.palette;
        final done = khatma.doneToday;
        final (a, b) = khatma.nextRange;
        // The next occasion within a month (none while one is on).
        final next = IslamicOccasions.on() == null
            ? IslamicOccasions.upcoming().firstOrNull
            : null;
        final now = DateTime.now();
        final soon = next == null
            ? 0
            : next.$2.difference(DateTime(now.year, now.month, now.day)).inDays;
        final radius = BorderRadius.circular(16.radius);
        return Padding(
          padding: context.contentPadding(
            top: 12.height,
            maxWidth: kHomeMaxWidth,
          ),
          child: Column(
            children: [
              Material(
                color: palette.card,
                borderRadius: radius,
                child: InkWell(
                  borderRadius: radius,
                  onTap: () =>
                      RouterHandler.navigate(context, AppRouterKeys.wird),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.width,
                      vertical: 14.height,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: done
                            ? AppColors.secondary.withValues(alpha: 0.7)
                            : AppColors.primary.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox.square(
                          dimension: 44.radius,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: khatma.khatmaProgress,
                                strokeWidth: 3.5,
                                color: AppColors.secondary,
                                backgroundColor: AppColors.primary.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                              Icon(
                                done
                                    ? PhosphorIconsBold.check
                                    : PhosphorIconsFill.bookOpen,
                                color: done
                                    ? AppColors.secondaryDark
                                    : AppColors.primary,
                                size: 20.radius,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.width),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                done ? 'أتممت ورد اليوم ✓' : 'وردي اليومي',
                                style: TextStyle(
                                  fontFamily: AppFonts.kitab,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18.fontSize,
                                  color: done
                                      ? AppColors.secondaryDark
                                      : palette.text,
                                ),
                              ),
                              Text(
                                done
                                    ? '${_n(khatma.streak)} ${khatma.streak == 1 ? 'يوم' : 'أيام'} متواصلة • ختمات: ${_n(khatma.khatmas)}'
                                    : 'من صفحة ${_n(a)} إلى ${_n(b)}',
                                style: TextStyle(
                                  fontFamily: AppFonts.kitab,
                                  fontSize: 14.fontSize,
                                  color: palette.textSub,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          PhosphorIconsRegular.caretRight,
                          size: 16.radius,
                          color: palette.textSub,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (soon > 0 && soon <= 30) ...[
                SizedBox(height: 10.height),
                Material(
                  color: AppColors.secondary.withValues(alpha: 0.14),
                  borderRadius: radius,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: () => RouterHandler.navigate(
                      context,
                      next.$1 == Occasion.ramadan
                          ? AppRouterKeys.ramadan
                          : AppRouterKeys.occasions,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.width,
                        vertical: 12.height,
                      ),
                      child: Row(
                        children: [
                          const Text('🌙'),
                          SizedBox(width: 10.width),
                          Expanded(
                            child: Text(
                              next!.$1 == Occasion.ramadan
                                  ? 'بقي ${_n(soon)} ${soon <= 10 ? 'أيام' : 'يومًا'} على رمضان، جهّز وردك من الآن'
                                  : 'بقي ${_n(soon)} ${soon <= 10 ? 'أيام' : 'يومًا'} على ${next.$1.label}',
                              style: TextStyle(
                                fontFamily: AppFonts.kitab,
                                fontSize: 15.fontSize,
                                color: palette.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
