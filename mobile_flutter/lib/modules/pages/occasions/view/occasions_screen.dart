import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/foreground_ticker.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/prayer/prayer_scheduler.dart';
import '../../../../core/services/prayer/prayer_times_repository.dart';
import '../../../../core/services/worship/islamic_occasions.dart';
import '../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/constant/app_links.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../ramadan/view/widgets/ramadan_decor.dart';
import 'widgets/occasion_decor.dart';

String _n(int v) => convertToArabic('$v');

/// Eid prayer: about a quarter of an hour after sunrise.
DateTime eidPrayerTime(DayPrayerTimes t) =>
    t.sunrise.add(const Duration(minutes: 15));

/// The occasion of today (Eid prayer, takbir, sunan, duas) and the coming
/// occasions with their dates.
class OccasionsScreen extends StatelessWidget {
  const OccasionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = context.isDarkTheme ? Colors.white : AppColors.primaryDark;
    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: GradientAppBar(
        title: 'المناسبات والأعياد',
        leadingIconColor: fg,
        titleStyle: TextStyle(
          color: fg,
          fontWeight: FontWeight.w600,
          fontSize: 22.fontSize,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: RamadanCalendar.revision,
        builder: (context, _, _) {
          final today = IslamicOccasions.on();
          final o = today?.occasion;
          return ListView(
            padding: context.contentPadding(
              top: 16.height,
              bottom: 32.height,
              maxWidth: kMaxContentWidth,
            ),
            children: [
              if (o != null) ...[
                OccasionBanner(
                  occasion: o,
                  title: o.isEid ? 'عيد ${o.label} مبارك' : o.label,
                  subtitle: IslamicOccasions.greeting(
                    o,
                    RamadanCalendar.hijri().hYear,
                  ),
                  child: o.isEid
                      ? _ShareGreeting(occasion: o)
                      : (o == Occasion.ramadan
                            ? FilledButton(
                                onPressed: () => RouterHandler.navigate(
                                  context,
                                  AppRouterKeys.ramadan,
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.secondary,
                                  foregroundColor: RamadanColors.night,
                                ),
                                child: const Text('افتح رمضان'),
                              )
                            : null),
                ),
                SizedBox(height: 14.height),
                _Virtue(text: IslamicOccasions.virtue(o)),
                if (o.isEid && (today!.day == 1)) ...[
                  SizedBox(height: 14.height),
                  const _EidPrayerCard(),
                ],
                if (o.isEid || o == Occasion.dhulHijjahTen) ...[
                  SizedBox(height: 14.height),
                  const _TakbirCounter(),
                ],
                for (final s in IslamicOccasions.sections(o)) ...[
                  SizedBox(height: 14.height),
                  _SectionCard(section: s),
                ],
                SizedBox(height: 22.height),
              ],
              _Upcoming(),
            ],
          );
        },
      ),
    );
  }
}

class _ShareGreeting extends StatelessWidget {
  const _ShareGreeting({required this.occasion});
  final Occasion occasion;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.icon(
        onPressed: () {
          final box = context.findRenderObject() as RenderBox?;
          SharePlus.instance.share(
            ShareParams(
              text:
                  '${IslamicOccasions.greeting(occasion)}\n\nمن تطبيق رفيق المسلم\n${AppLinks.shareLink}',
              sharePositionOrigin: box == null
                  ? null
                  : box.localToGlobal(Offset.zero) & box.size,
            ),
          );
        },
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: RamadanColors.night,
        ),
        icon: const Icon(PhosphorIconsRegular.shareNetwork),
        label: const Text('شارك التهنئة'),
      ),
    );
  }
}

class _Virtue extends StatelessWidget {
  const _Virtue({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(16.radius),
      decoration: BoxDecoration(
        color: palette.primaryBg,
        borderRadius: BorderRadius.circular(18.radius),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppFonts.kitab,
          fontSize: 17.fontSize,
          height: 1.7,
          color: palette.text,
        ),
      ),
    );
  }
}

/// Today's Eid prayer time and a countdown to it.
class _EidPrayerCard extends StatefulWidget {
  const _EidPrayerCard();

  @override
  State<_EidPrayerCard> createState() => _EidPrayerCardState();
}

class _EidPrayerCardState extends State<_EidPrayerCard>
    with ForegroundTickerMixin {
  static final intl.DateFormat _time = intl.DateFormat.jm('ar');
  static final intl.NumberFormat _two = intl.NumberFormat('00', 'ar');
  DateTime? _prayer;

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
    if (mounted) setState(() => _prayer = eidPrayerTime(t));
  }

  @override
  void onForegroundTick() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final p = _prayer;
    if (p == null) return const SizedBox.shrink();
    final left = p.difference(DateTime.now());
    return Container(
      padding: EdgeInsets.all(16.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.radius),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const Icon(PhosphorIconsFill.mosque, color: AppColors.secondary),
          SizedBox(width: 12.width),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'صلاة العيد حوالي ${_time.format(p)}',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontWeight: FontWeight.w800,
                    fontSize: 17.fontSize,
                    color: palette.text,
                  ),
                ),
                Text(
                  'الموعد الدقيق يعلنه مسجدك أو الأوقاف',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 13.fontSize,
                    color: palette.textSub,
                  ),
                ),
              ],
            ),
          ),
          if (!left.isNegative)
            Text(
              '${_two.format(left.inHours)}:${_two.format(left.inMinutes % 60)}:${_two.format(left.inSeconds % 60)}',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontWeight: FontWeight.w800,
                fontSize: 18.fontSize,
                color: AppColors.secondaryDark,
              ),
            ),
        ],
      ),
    );
  }
}

/// The takbir with a tap counter.
class _TakbirCounter extends StatefulWidget {
  const _TakbirCounter();

  @override
  State<_TakbirCounter> createState() => _TakbirCounterState();
}

class _TakbirCounterState extends State<_TakbirCounter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(16.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.radius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Text(
            IslamicOccasions.takbir,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 19.fontSize,
              height: 1.8,
              fontWeight: FontWeight.w600,
              color: palette.primary,
            ),
          ),
          SizedBox(height: 12.height),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(
                dimension: 76.radius,
                child: FilledButton(
                  onPressed: () => setState(() => _count++),
                  style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    _n(_count),
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontWeight: FontWeight.w800,
                      fontSize: 24.fontSize,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.width),
              IconButton(
                tooltip: 'تصفير',
                onPressed: () => setState(() => _count = 0),
                icon: const Icon(PhosphorIconsRegular.arrowCounterClockwise),
              ),
            ],
          ),
          Text(
            'اضغط مع كل تكبيرة',
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 13.fontSize,
              color: palette.textSub,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});
  final OccasionSection section;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(16.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.radius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            section.title,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontWeight: FontWeight.w800,
              fontSize: 17.fontSize,
              color: palette.text,
            ),
          ),
          SizedBox(height: 8.height),
          for (final line in section.lines)
            Padding(
              padding: EdgeInsets.only(bottom: 8.height),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 9.height),
                    child: Container(
                      width: 6.radius,
                      height: 6.radius,
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.width),
                  Expanded(
                    child: SelectableText(
                      line,
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontSize: 15.fontSize,
                        height: 1.7,
                        color: palette.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Coming occasions with their Hijri / Gregorian dates and days left.
class _Upcoming extends StatelessWidget {
  static final intl.DateFormat _date = intl.DateFormat('d MMMM yyyy', 'ar');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final list = IslamicOccasions.upcoming();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'المناسبات القادمة',
          style: TextStyle(
            fontFamily: AppFonts.kitab,
            fontWeight: FontWeight.w800,
            fontSize: 18.fontSize,
            color: palette.text,
          ),
        ),
        SizedBox(height: 10.height),
        for (final (o, date) in list)
          Container(
            margin: EdgeInsets.only(bottom: 10.height),
            padding: EdgeInsets.symmetric(
              horizontal: 16.width,
              vertical: 12.height,
            ),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(16.radius),
              border: Border.all(
                color: o.isEid
                    ? AppColors.secondary.withValues(alpha: 0.6)
                    : AppColors.primary.withValues(alpha: 0.12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  o.isEid ? PhosphorIconsRegular.confetti : PhosphorIconsRegular.calendarCheck,
                  color: o.isEid ? AppColors.secondaryDark : palette.primary,
                ),
                SizedBox(width: 12.width),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.label,
                        style: TextStyle(
                          fontFamily: AppFonts.kitab,
                          fontWeight: FontWeight.w700,
                          fontSize: 16.fontSize,
                          color: palette.text,
                        ),
                      ),
                      Text(
                        '${_hijri(date)} • ${_date.format(date)}',
                        style: TextStyle(
                          fontFamily: AppFonts.kitab,
                          fontSize: 13.fontSize,
                          color: palette.textSub,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'بعد ${_n(date.difference(today).inDays)} يوم',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 13.fontSize,
                    fontWeight: FontWeight.w600,
                    color: palette.primary,
                  ),
                ),
              ],
            ),
          ),
        Text(
          'المواعيد بالحساب الفلكي، وقد تختلف يومًا حسب رؤية الهلال. '
          'يمكنك تعديل التاريخ الهجري من الإعدادات.',
          style: TextStyle(
            fontFamily: AppFonts.kitab,
            fontSize: 12.fontSize,
            color: palette.textSub,
          ),
        ),
      ],
    );
  }

  static String _hijri(DateTime d) {
    final h = RamadanCalendar.hijri(d);
    return HijriCalendar.setLocal(
      'ar',
    ).format(h.hYear, h.hMonth, h.hDay, 'dd MMMM yyyy');
  }
}
