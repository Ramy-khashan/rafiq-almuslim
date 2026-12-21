import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_assets.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/services/worship/ramadan_calendar.dart';
import '../../../ramadan/view/widgets/ramadan_decor.dart';
import '../../controller/home_cubit.dart';
import 'clock_text.dart';
import 'duha_time_line.dart';
import 'enable_prayer_times.dart';
import 'header_dates.dart';
import 'next_prayer_countdown.dart';
import 'prayer_times_row.dart';
import 'section_title.dart';

/// Gradient header: dates, clock, next-prayer countdown and today's times.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: context.palette.header,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36.radius)),
      ),
      child: SafeArea(
        top: true,
        bottom: false,

        child: Stack(
          children: [
            PositionedDirectional(
              bottom: 0,
              start: 0,
              end: 0,
              child: Opacity(
                opacity: dark ? 0.06 : 0.15,
                child: Image.asset(
                  AppAssets.mosqueImage,
                  height: 120.height,
                  cacheHeight: context.cacheExtent(120.height),
                  fit: BoxFit.fill,
                ),
              ),
            ),
            // Lanterns and a crescent through Ramadan.
            if (RamadanCalendar.isRamadan())
              const Positioned.fill(
                child: Opacity(
                  opacity: 0.55,
                  // Clear of the location button (left) and the dates (right).
                  child: CustomPaint(
                    painter: RamadanSkyPainter(
                      lanternX: [0.3, 0.42],
                      crescent: false,
                    ),
                  ),
                ),
              ),
            PositionedDirectional(
              top: -40.radius,
              start: -40.radius,
              child: _Ring(
                size: 160.radius,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            PositionedDirectional(
              bottom: 30.height,
              end: -50.radius,
              child: _Ring(
                size: 100.radius,
                color: AppColors.secondary.withValues(alpha: 0.08),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: context.contentPadding(
                  top: 18.height,
                  bottom: 28.height,
                  maxWidth: kHomeMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HeaderDates()
                        .animate()
                        .fade(duration: 500.ms)
                        .slideY(begin: -0.2, end: 0, duration: 500.ms),
                    SizedBox(height: 16.height),
                    const RepaintBoundary(child: ClockText())
                        .animate()
                        .fade(duration: 600.ms, delay: 100.ms)
                        .scale(
                          begin: const Offset(0.85, 0.85),
                          end: const Offset(1.0, 1.0),
                          duration: 600.ms,
                          delay: 100.ms,
                        ),
                    SizedBox(height: 20.height),
                    const _PrayerSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rebuilds only when the availability or the list of times changes.
class _PrayerSection extends StatelessWidget {
  const _PrayerSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (p, c) =>
          p.hasTimes != c.hasTimes ||
          p.prayTimes != c.prayTimes ||
          p.usingDefaultLocation != c.usingDefaultLocation,
      builder: (context, state) {
        if (!state.hasTimes) return const EnablePrayerTimes();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RepaintBoundary(child: NextPrayerCountdown()),
            SizedBox(height: 12.height),
            PrayerTimesRow(times: state.prayTimes),
            // Duha on the side, apart from the five prayers.
            SizedBox(height: 10.height),
            const DuhaTimeLine(),
            if (state.usingDefaultLocation) ...[
              SizedBox(height: 10.height),
              const DefaultLocationHint(),
            ],
          ],
        );
      },
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.5),
      ),
    );
  }
}
