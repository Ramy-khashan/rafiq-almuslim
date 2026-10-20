import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/models/home_models.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Today's five prayers. Spread across the width when they fit (tablets,
/// landscape), otherwise a horizontal list.
class PrayerTimesRow extends StatelessWidget {
  const PrayerTimesRow({super.key, required this.times});

  final List<PrayTimeModel> times;

  @override
  Widget build(BuildContext context) {
    final cardWidth = 82.width;
    final gap = 10.width;
    final height =
        (context.isTablet ? 120.height : 100.height) * context.textFactor;
    return SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, c) {
              final needed =
                  times.length * cardWidth + (times.length - 1) * gap;
              if (needed <= c.maxWidth) {
                // Same visual order as the scrolling list below.
                return Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    for (var i = 0; i < times.length; i++) ...[
                      if (i > 0) SizedBox(width: gap),
                      Expanded(child: PrayerCard(prayTime: times[i])),
                    ],
                  ],
                );
              }
              return ListView.separated(
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                reverse: true,
                physics: const BouncingScrollPhysics(),
                itemCount: times.length,
                separatorBuilder: (_, _) => SizedBox(width: gap),
                itemBuilder: (context, index) => SizedBox(
                  width: cardWidth,
                  child: PrayerCard(prayTime: times[index]),
                ),
              );
            },
          ),
        )
        .animate()
        .fade(duration: 600.ms, delay: 300.ms)
        .slideY(begin: 0.3, end: 0, duration: 600.ms, delay: 300.ms);
  }
}

class PrayerCard extends StatelessWidget {
  const PrayerCard({super.key, required this.prayTime});

  final PrayTimeModel prayTime;

  @override
  Widget build(BuildContext context) {
    final icon = 26.radius;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(18.radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      padding: EdgeInsets.symmetric(vertical: 10.height, horizontal: 8.width),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Image.asset(
            prayTime.img,
            width: icon,
            height: icon,
            cacheWidth: context.cacheExtent(icon),
            color: Colors.white,
          ),
          SizedBox(height: 4.height),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              prayTime.prayTitle,
              style: AppTextStyles.prayerName(context, color: Colors.white),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              prayTime.time,
              style: AppTextStyles.prayerTime(context, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
