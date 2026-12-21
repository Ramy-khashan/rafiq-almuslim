import 'dart:math' as math;
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/components/foreground_ticker.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/services/prayer/prayer_scheduler.dart';
import '../../../../../core/services/prayer/prayer_times_repository.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../../core/services/worship/ramadan_records.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/constant/storage_key.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/shared_preferance_utils.dart';
import '../../../home/view/widgets/section_title.dart' show kHomeMaxWidth;

String _n(int v) => convertToArabic('$v');

/// Ramadan night palette: the brand teal deepened toward night, with gold.
class RamadanColors {
  RamadanColors._();

  static const night = Color(0xFF062A2E);
  static const deep = Color(0xFF033F40);
  static const glow = Color(0xFFFFD98A);

  static const gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [night, deep, AppColors.primary],
    stops: [0, 0.55, 1],
  );
}

/// Hanging lanterns (fawanees), a crescent and stars, painted in gold in a
/// band at the top ([bandHeight] at most), so the drawing keeps its size
/// whatever the box. Lanterns hang at [lanternX] (fractions of the width,
/// measured from the left), the crescent near the right edge.
class RamadanSkyPainter extends CustomPainter {
  const RamadanSkyPainter({
    this.lanternX = const [0.08, 0.2, 0.32],
    this.bandHeight = 150,
    this.crescent = true,
  });

  final List<double> lanternX;
  final double bandHeight;

  /// Off where text sits in the top right (the home header's dates).
  final bool crescent;

  @override
  void paint(Canvas canvas, Size size) {
    final h = math.min(size.height, bandHeight);
    final gold = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final fill = Paint()..color = AppColors.secondary.withValues(alpha: 0.9);

    // Stars.
    final rnd = math.Random(7);
    final star = Paint()..color = Colors.white.withValues(alpha: 0.55);
    for (var i = 0; i < 22; i++) {
      final p = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * h);
      canvas.drawCircle(p, rnd.nextDouble() * 1.3 + 0.4, star);
    }

    // Crescent near the right edge.
    final c = Offset(size.width - h * 0.3, h * 0.2);
    final r = h * 0.12;
    if (crescent) _crescent(canvas, c, r);
    _lanterns(canvas, size, h, gold, fill);
  }

  void _crescent(Canvas canvas, Offset c, double r) {
    final moon = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: c.translate(-r * 0.45, -r * 0.2),
          radius: r * 0.9,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, moon, cut),
      Paint()..color = RamadanColors.glow,
    );
  }

  void _lanterns(Canvas canvas, Size size, double h, Paint gold, Paint fill) {
    // Lanterns hanging from the top edge.
    for (var i = 0; i < lanternX.length; i++) {
      final x = size.width * lanternX[i];
      final top = h * (0.12 + (i.isOdd ? 0.12 : 0.0));
      final lh = h * 0.28;
      final w = lh * 0.55;
      canvas.drawLine(Offset(x, 0), Offset(x, top), gold);
      canvas.drawPath(
        Path()
          ..moveTo(x - w * 0.3, top + lh * 0.12)
          ..lineTo(x, top)
          ..lineTo(x + w * 0.3, top + lh * 0.12)
          ..close(),
        fill,
      );
      final body = Path()
        ..moveTo(x - w * 0.35, top + lh * 0.12)
        ..lineTo(x + w * 0.35, top + lh * 0.12)
        ..lineTo(x + w * 0.5, top + lh * 0.5)
        ..lineTo(x + w * 0.3, top + lh * 0.88)
        ..lineTo(x - w * 0.3, top + lh * 0.88)
        ..lineTo(x - w * 0.5, top + lh * 0.5)
        ..close();
      canvas.drawCircle(
        Offset(x, top + lh * 0.5),
        w * 0.75,
        Paint()
          ..color = RamadanColors.glow.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawPath(
        body,
        Paint()..color = RamadanColors.glow.withValues(alpha: 0.35),
      );
      canvas.drawPath(body, gold);
      canvas.drawLine(
        Offset(x, top + lh * 0.12),
        Offset(x, top + lh * 0.88),
        Paint()
          ..color = AppColors.secondary
          ..strokeWidth = 1,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, top + lh * 0.93),
          width: w * 0.5,
          height: lh * 0.08,
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(RamadanSkyPainter old) =>
      old.lanternX != lanternX ||
      old.bandHeight != bandHeight ||
      old.crescent != crescent;
}

/// "رمضان كريم" banner with the day of Ramadan (or the days until it).
class RamadanBanner extends StatelessWidget {
  const RamadanBanner({
    super.key,
    required this.day,
    required this.inRamadan,
    this.child,
  });

  final int day;
  final bool inRamadan;

  /// Extra content under the title (the home card puts the countdown here).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final year = RamadanCalendar.year();
    final subtitle = inRamadan
        ? 'اليوم ${_n(day)} من رمضان • ${RamadanCalendar.isLastTen(day) ? 'العشر الأواخر' : 'بقي ${_n(RamadanCalendar.days - day)} يوم'}'
        : 'استعد لرمضان';
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.radius),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: RamadanColors.gradient),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: RamadanSkyPainter()),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20.width,
                84.height,
                20.width,
                18.height,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    inRamadan ? 'رمضان كريم' : 'رمضان ${_n(year)}',
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontWeight: FontWeight.w800,
                      fontSize: 28.fontSize,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontSize: 15.fontSize,
                      color: RamadanColors.glow,
                    ),
                  ),
                  if (child != null) ...[SizedBox(height: 14.height), child!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Home card in Ramadan: the banner, iftar / suhoor countdown and shortcuts
/// to tonight's tarawih, the wird and the challenges.
class RamadanHomeCard extends StatefulWidget {
  const RamadanHomeCard({super.key});

  @override
  State<RamadanHomeCard> createState() => _RamadanHomeCardState();
}

class _RamadanHomeCardState extends State<RamadanHomeCard>
    with ForegroundTickerMixin {
  static final intl.NumberFormat _two = intl.NumberFormat('00', 'ar');
  DayPrayerTimes? _today;
  DayPrayerTimes? _tomorrow;

  @override
  void initState() {
    super.initState();
    _loadTimes();
  }

  Future<void> _loadTimes() async {
    // Without a shared location these are Cairo's times, like the header.
    final repo = await PrayerTimesRepository.instance();
    final loc = PrayerScheduler.readLocation();
    final now = DateTime.now();
    DayPrayerTimes at(DateTime d) => repo.timesFor(
      d,
      latitude: loc.$1,
      longitude: loc.$2,
      method: PrayerScheduler.readMethod(),
    );
    if (!mounted) return;
    setState(() {
      _today = at(now);
      _tomorrow = at(now.add(const Duration(days: 1)));
    });
  }

  @override
  void onForegroundTick() => setState(() {});

  String _fmt(Duration d) =>
      '${_two.format(d.inHours)}:${_two.format(d.inMinutes % 60)}:${_two.format(d.inSeconds % 60)}';

  /// Next iftar (maghrib) or suhoor end (imsak, 10 minutes before fajr).
  (String, Duration)? get _countdown {
    final t = _today;
    if (t == null) return null;
    final now = DateTime.now();
    if (now.isBefore(t.fajr.subtract(const Duration(minutes: 10)))) {
      return (
        'الإمساك بعد',
        t.fajr.subtract(const Duration(minutes: 10)).difference(now),
      );
    }
    if (now.isBefore(t.maghrib)) {
      return ('الإفطار بعد', t.maghrib.difference(now));
    }
    final next = _tomorrow;
    if (next == null) return null;
    return (
      'السحور حتى',
      next.fajr.subtract(const Duration(minutes: 10)).difference(now),
    );
  }

  @override
  Widget build(BuildContext context) {
    final day = RamadanCalendar.day();
    final cd = _countdown;
    Widget chip(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: Material(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.radius),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 10.height,
              horizontal: 6.width,
            ),
            child: Column(
              children: [
                Icon(icon, color: RamadanColors.glow, size: 22.radius),
                SizedBox(height: 4.height),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 13.fontSize,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final tarawihDone = TarawihTracker.instance.prayed(day);
    final wirdDone = KhatmaService.instance.doneToday;
    return Padding(
      padding: context.contentPadding(top: 14.height, maxWidth: kHomeMaxWidth),
      child: RamadanBanner(
        day: day,
        inRamadan: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cd != null)
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: 10.height,
                  horizontal: 14.width,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14.radius),
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      cd.$1,
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontSize: 16.fontSize,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _fmt(cd.$2),
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontWeight: FontWeight.w800,
                        fontSize: 22.fontSize,
                        color: RamadanColors.glow,
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 12.height),
            Row(
              children: [
                chip(
                  tarawihDone
                      ? PhosphorIconsFill.checkCircle
                      : PhosphorIconsFill.moonStars,
                  tarawihDone ? 'صلّيت التراويح' : 'تراويح الليلة',
                  () => RouterHandler.navigate(context, AppRouterKeys.ramadan),
                ),
                SizedBox(width: 8.width),
                chip(
                  wirdDone
                      ? PhosphorIconsFill.checkCircle
                      : PhosphorIconsFill.books,
                  wirdDone ? 'أتممت وردك' : 'ورد اليوم',
                  () => RouterHandler.navigate(context, AppRouterKeys.wird),
                ),
                SizedBox(width: 8.width),
                chip(
                  PhosphorIconsFill.trophy,
                  'تحديات ${_n(RamadanChallenges.instance.pointsOn(day))} نقطة',
                  () => RouterHandler.navigate(context, AppRouterKeys.ramadan),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Greets the user once on the first app open of each Ramadan.
Future<void> maybeGreetRamadan(BuildContext context) async {
  if (!RamadanCalendar.isRamadan()) return;
  final year = RamadanCalendar.year();
  // The developer preview greets every time it is switched on.
  if (!RamadanCalendar.previewEnabled &&
      PreferenceUtils.getInt(StorageKey.ramadanGreetedYear) == year) {
    return;
  }
  await PreferenceUtils.setInt(StorageKey.ramadanGreetedYear, year);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (c) => Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.radius),
      ),
      child: RamadanBanner(
        day: RamadanCalendar.day(),
        inRamadan: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '﴿شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ﴾\n'
              'جهّزنا لك ختمة رمضان، ومتابعة التراويح، وتحديات يومية. '
              'كل عام وأنت بخير 🌙',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 16.fontSize,
                height: 1.7,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 14.height),
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                RouterHandler.navigate(context, AppRouterKeys.ramadan);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: RamadanColors.night,
              ),
              child: const Text('ابدأ رمضان'),
            ),
          ],
        ),
      ),
    ),
  );
}
