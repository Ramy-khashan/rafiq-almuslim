import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/models/home_models.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Today's five prayers, always in one row that fits the width (no
/// scrolling): each card takes an equal share and its text scales down.
class PrayerTimesRow extends StatelessWidget {
  const PrayerTimesRow({super.key, required this.times});

  final List<PrayTimeModel> times;

  @override
  Widget build(BuildContext context) {
    final gap = 6.width;
    final height =
        (context.isTablet ? 116.height : 92.height) * context.textFactor;
    return SizedBox(
          height: height,
          child: Row(
            // Same order the cards always had.
            textDirection: TextDirection.ltr,
            children: [
              for (var i = 0; i < times.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(child: PrayerCard(prayTime: times[i])),
              ],
            ],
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
    final icon = 22.radius;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16.radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      padding: EdgeInsets.symmetric(vertical: 8.height, horizontal: 4.width),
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
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              prayTime.prayTitle,
              maxLines: 1,
              style: AppTextStyles.prayerName(context, color: Colors.white),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              prayTime.time,
              maxLines: 1,
              style: AppTextStyles.prayerTime(context, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
