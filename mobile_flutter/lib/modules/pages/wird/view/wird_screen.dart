import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/worship/khatma_service.dart';
import '../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../core/services/worship/worship_reminders.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import 'widgets/wird_celebration.dart';
import 'widgets/wird_settings_card.dart';

String _n(int v) => convertToArabic('$v');

/// Opens the mushaf on [first]..[last]; [wird] adds the "done" bar.
Future<void> openQuranRange(
  BuildContext context,
  int first,
  int last, {
  bool wird = false,
}) async {
  final surahs = await FullQuranModelLoader.loadAll();
  if (!context.mounted) return;
  await RouterHandler.navigate<void>(
    context,
    AppRouterKeys.mushafReader,
    extra: MushafReaderArgs.range(surahs, first, last, wird: wird),
  );
}

/// The daily wird: today's pages, khatma progress, streak, the Ramadan goal
/// and the reminders.
class WirdScreen extends StatefulWidget {
  const WirdScreen({super.key});

  @override
  State<WirdScreen> createState() => _WirdScreenState();
}

class _WirdScreenState extends State<WirdScreen> {
  final _khatma = KhatmaService.instance;
  late final Future<List<FullQuranModel>> _surahs =
      FullQuranModelLoader.loadAll();

  Future<void> _markRead() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('قرأت وردك؟'),
        content: const Text(
          'سيتم تسجيل ورد اليوم كمكتمل والانتقال للورد التالي.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('ليس بعد'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('نعم، أتممته'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final r = await _khatma.complete();
    await WorshipReminders.wirdDoneToday();
    if (mounted) await showWirdCelebration(context, r);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = context.isDarkTheme ? Colors.white : AppColors.primaryDark;
    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: GradientAppBar(
        title: 'وردي اليومي',
        leadingIconColor: fg,
        titleStyle: TextStyle(
          color: fg,
          fontWeight: FontWeight.w500,
          fontSize: 23.fontSize,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          _khatma.revision,
          RamadanCalendar.revision,
        ]),
        builder: (context, _) => FutureBuilder<List<FullQuranModel>>(
          future: _surahs,
          builder: (context, snap) {
            final surahs = snap.data ?? const <FullQuranModel>[];
            return ListView(
              padding: context.contentPadding(
                top: 16.height,
                bottom: 32.height,
                maxWidth: kMaxContentWidth,
              ),
              children: [
                _ProgressCard(khatma: _khatma),
                SizedBox(height: 14.height),
                _TodayCard(
                  khatma: _khatma,
                  surahs: surahs,
                  onRead: (a, b) => openQuranRange(context, a, b, wird: true),
                  onMarkRead: _markRead,
                ),
                if (RamadanCalendar.isRamadan()) ...[
                  SizedBox(height: 14.height),
                  RamadanGoalCard(khatma: _khatma),
                ],
                SizedBox(height: 14.height),
                _Encouragement(text: KhatmaService.encouragementOfDay()),
                SizedBox(height: 14.height),
                WirdSettingsCard(khatma: _khatma, surahs: surahs),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Name of the surah on [page] (the last one starting on or before it).
String surahOnPage(List<FullQuranModel> surahs, int page) {
  if (surahs.isEmpty) return '';
  final i = surahs.lastIndexWhere((s) => (s.pages.first as int) <= page);
  return surahs[i < 0 ? 0 : i].arabicName;
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.khatma});
  final KhatmaService khatma;

  @override
  Widget build(BuildContext context) {
    final percent = (khatma.khatmaProgress * 100).round();
    Widget stat(FaIconData icon, String value, String label) => Expanded(
      child: Column(
        children: [
          FaIcon(icon, color: AppColors.secondaryLight, size: 18.radius),
          SizedBox(height: 6.height),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontWeight: FontWeight.w800,
              fontSize: 20.fontSize,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 12.fontSize,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: EdgeInsets.all(18.radius),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF06797A), AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(22.radius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'الختمة الحالية',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 16.fontSize,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                '${_n(percent)}٪',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontWeight: FontWeight.w800,
                  fontSize: 18.fontSize,
                  color: AppColors.secondaryLight,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.height),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: khatma.khatmaProgress,
              minHeight: 10.height,
              color: AppColors.secondary,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          SizedBox(height: 6.height),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'وصلت إلى صفحة ${_n(khatma.nextPage)} من ${_n(Mushaf.pages)}',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 13.fontSize,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
          SizedBox(height: 16.height),
          Row(
            children: [
              stat(FontAwesomeIcons.trophy, _n(khatma.khatmas), 'ختمات'),
              stat(FontAwesomeIcons.fire, _n(khatma.streak), 'أيام متواصلة'),
              stat(
                FontAwesomeIcons.bookOpen,
                _n(khatma.totalPagesRead),
                'صفحة قرأتها',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.khatma,
    required this.surahs,
    required this.onRead,
    required this.onMarkRead,
  });

  final KhatmaService khatma;
  final List<FullQuranModel> surahs;
  final void Function(int first, int last) onRead;
  final VoidCallback onMarkRead;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final done = khatma.doneToday;
    final (a, b) = khatma.nextRange;
    final pages = b - a + 1;
    final title = done ? 'أتممت ورد اليوم ✓' : 'ورد اليوم';
    final from = surahOnPage(surahs, a);
    final to = surahOnPage(surahs, b);
    return Container(
      padding: EdgeInsets.all(18.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(
          color: done
              ? AppColors.secondary
              : AppColors.primary.withValues(alpha: 0.15),
          width: done ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontWeight: FontWeight.w800,
              fontSize: 19.fontSize,
              color: done ? AppColors.secondaryDark : palette.text,
            ),
          ),
          SizedBox(height: 6.height),
          Text(
            done
                ? 'تقبّل الله. إن أردت الزيادة، فهذا الورد التالي (اختياري):'
                : 'من صفحة ${_n(a)} إلى ${_n(b)} • ${_n(pages)} ${pages == 1 ? 'صفحة' : 'صفحات'}',
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 15.fontSize,
              color: palette.textSub,
            ),
          ),
          if (from.isNotEmpty) ...[
            SizedBox(height: 4.height),
            Text(
              done
                  ? 'صفحة ${_n(a)} إلى ${_n(b)} • $from${from == to ? '' : ' - $to'}'
                  : from == to
                  ? from
                  : '$from - $to',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 15.fontSize,
                fontWeight: FontWeight.w600,
                color: palette.primary,
              ),
            ),
          ],
          SizedBox(height: 14.height),
          FilledButton.icon(
            onPressed: () => onRead(a, b),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: Size.fromHeight(50.radius),
            ),
            icon: const Icon(PhosphorIconsFill.books),
            label: Text(
              done ? 'اقرأ وردًا إضافيًا' : 'اقرأ وردك',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontWeight: FontWeight.w700,
                fontSize: 17.fontSize,
              ),
            ),
          ),
          if (!done) ...[
            SizedBox(height: 8.height),
            OutlinedButton(
              onPressed: onMarkRead,
              style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(46.radius),
              ),
              child: const Text('قرأته من مصحفي، سجّل إتمامه'),
            ),
          ],
        ],
      ),
    );
  }
}

/// This Ramadan's khatma goal: pages read, pace and the goal picker.
class RamadanGoalCard extends StatelessWidget {
  const RamadanGoalCard({super.key, required this.khatma});
  final KhatmaService khatma;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final goal = khatma.ramadanGoal;
    final target = goal * Mushaf.pages;
    final read = khatma.ramadanPages;
    return Container(
      padding: EdgeInsets.all(18.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text('🌙 '),
              Text(
                'ختمة رمضان',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontWeight: FontWeight.w800,
                  fontSize: 18.fontSize,
                  color: palette.text,
                ),
              ),
              const Spacer(),
              if (goal > 0)
                Text(
                  khatma.ramadanOnTrack ? 'على المسار ✓' : 'متأخر قليلًا',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 13.fontSize,
                    color: khatma.ramadanOnTrack
                        ? palette.primary
                        : AppColors.secondaryDark,
                  ),
                ),
            ],
          ),
          SizedBox(height: 6.height),
          Text(
            goal == 0
                ? 'حدّد عدد الختمات التي تريد إتمامها في رمضان، وسيحسب التطبيق وردك اليومي.'
                : 'قرأت ${_n(read)} من ${_n(target)} صفحة • ختمت ${_n(khatma.ramadanKhatmas)} من ${_n(goal)}',
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 14.fontSize,
              color: palette.textSub,
            ),
          ),
          if (goal > 0) ...[
            SizedBox(height: 8.height),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: target == 0 ? 0 : (read / target).clamp(0, 1),
                minHeight: 8.height,
                color: AppColors.secondary,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              ),
            ),
            if (khatma.ramadanDailyTarget > 0) ...[
              SizedBox(height: 6.height),
              Text(
                'وردك اليومي لبلوغ هدفك: ${_n(khatma.ramadanDailyTarget)} صفحة',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 13.fontSize,
                  fontWeight: FontWeight.w600,
                  color: palette.primary,
                ),
              ),
            ],
          ],
          SizedBox(height: 10.height),
          Wrap(
            spacing: 8.width,
            runSpacing: 8.height,
            children: [
              for (final g in KhatmaService.ramadanGoalChoices)
                ChoiceChip(
                  label: Text(
                    g == 0
                        ? 'بدون هدف'
                        : g == 1
                        ? 'ختمة'
                        : g == 2
                        ? 'ختمتين'
                        : '${_n(g)} ختمات',
                  ),
                  selected: g == goal,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontFamily: AppFonts.kitab,
                    color: g == goal ? Colors.white : palette.text,
                  ),
                  onSelected: (_) async {
                    await khatma.setRamadanGoal(g);
                    await WorshipReminders.reschedule();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Encouragement extends StatelessWidget {
  const _Encouragement({required this.text});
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
      child: Row(
        children: [
          FaIcon(
            FontAwesomeIcons.quoteRight,
            color: palette.primary,
            size: 18.radius,
          ),
          SizedBox(width: 12.width),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 16.fontSize,
                height: 1.7,
                color: palette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
