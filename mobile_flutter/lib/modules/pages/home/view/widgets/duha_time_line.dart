import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../../core/services/prayer/prayer_scheduler.dart';
import '../../../../../core/services/prayer/prayer_times_repository.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Duha (forenoon) prayer, shown on the side of the five prayers: from about
/// 15 minutes after sunrise (once the sun has risen a spear's length) until
/// about 10 minutes before Dhuhr (the zenith).
class DuhaTimeLine extends StatefulWidget {
  const DuhaTimeLine({super.key});

  static const Duration afterSunrise = Duration(minutes: 15);
  static const Duration beforeDhuhr = Duration(minutes: 10);

  /// Duha window of [t].
  static (DateTime, DateTime) window(DayPrayerTimes t) =>
      (t.sunrise.add(afterSunrise), t.dhuhr.subtract(beforeDhuhr));

  @override
  State<DuhaTimeLine> createState() => _DuhaTimeLineState();
}

class _DuhaTimeLineState extends State<DuhaTimeLine> {
  static final intl.DateFormat _time = intl.DateFormat.jm('ar');
  (DateTime, DateTime)? _window;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = await PrayerTimesRepository.instance();
    final loc = PrayerScheduler.readLocation();
    final t = repo.timesFor(
      DateTime.now(),
      latitude: loc.$1,
      longitude: loc.$2,
      method: PrayerScheduler.readMethod(),
    );
    if (mounted) setState(() => _window = DuhaTimeLine.window(t));
  }

  @override
  Widget build(BuildContext context) {
    final w = _window;
    if (w == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final active = now.isAfter(w.$1) && now.isBefore(w.$2);
    final style = TextStyle(
      fontFamily: AppFonts.kitab,
      fontSize: 13.fontSize,
      color: Colors.white.withValues(alpha: 0.85),
    );
    return Semantics(
      label: 'صلاة الضحى من ${_time.format(w.$1)} إلى ${_time.format(w.$2)}',
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(
            PhosphorIconsRegular.sun,
            size: 15.radius,
            color: AppColors.secondaryLight,
          ),
          SizedBox(width: 6.width),
          Text('صلاة الضحى', style: style.copyWith(color: Colors.white)),
          SizedBox(width: 8.width),
          Flexible(
            child: Text(
              'من ${_time.format(w.$1)} إلى ${_time.format(w.$2)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (active) ...[
            SizedBox(width: 8.width),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 8.width,
                vertical: 2.height,
              ),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8.radius),
              ),
              child: Text(
                'وقتها الآن',
                style: style.copyWith(
                  fontSize: 11.fontSize,
                  color: AppColors.secondaryLight,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
