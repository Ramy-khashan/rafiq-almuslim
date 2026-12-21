import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/notification/notification_services.dart';
import '../../../../core/services/worship/khatma_service.dart';
import '../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../core/services/worship/ramadan_records.dart';
import '../../../../core/services/worship/worship_reminders.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../wird/view/wird_screen.dart';
import 'widgets/juz_listen_sheet.dart';
import 'widgets/ramadan_decor.dart';

String _n(int v) => convertToArabic('$v');

/// Ramadan: tonight's tarawih and its juz, the nights prayed, the khatma
/// goal and the daily challenges.
class RamadanScreen extends StatelessWidget {
  const RamadanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = context.isDarkTheme ? Colors.white : AppColors.primaryDark;
    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: GradientAppBar(
        title: 'رمضان كريم',
        leadingIconColor: fg,
        titleStyle: TextStyle(
          color: fg,
          fontWeight: FontWeight.w600,
          fontSize: 23.fontSize,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          RamadanCalendar.revision,
          TarawihTracker.instance.revision,
          RamadanChallenges.instance.revision,
          KhatmaService.instance.revision,
        ]),
        builder: (context, _) {
          final inRamadan = RamadanCalendar.isRamadan();
          final day = RamadanCalendar.day();
          return ListView(
            padding: context.contentPadding(
              top: 16.height,
              bottom: 32.height,
              maxWidth: kMaxContentWidth,
            ),
            children: [
              RamadanBanner(day: day, inRamadan: inRamadan),
              if (!inRamadan) ...[
                SizedBox(height: 14.height),
                _InfoCard(
                  text:
                      'تبدأ التراويح والتحديات في أول يوم من رمضان إن شاء الله. '
                      'ابدأ من الآن بورد يومي لتكون مستعدًا.',
                ),
              ] else ...[
                SizedBox(height: 14.height),
                _TonightCard(night: day),
                SizedBox(height: 14.height),
                _NightsGrid(today: day),
                SizedBox(height: 14.height),
                RamadanGoalCard(khatma: KhatmaService.instance),
                SizedBox(height: 8.height),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () =>
                        RouterHandler.navigate(context, AppRouterKeys.wird),
                    icon: const Icon(PhosphorIconsFill.books),
                    label: const Text('افتح وردي اليومي'),
                  ),
                ),
                SizedBox(height: 6.height),
                _ChallengesCard(day: day),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.text});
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
        style: TextStyle(
          fontFamily: AppFonts.kitab,
          fontSize: 15.fontSize,
          height: 1.7,
          color: palette.text,
        ),
      ),
    );
  }
}

/// Tonight: the juz to read or hear, and marking the tarawih prayed.
class _TonightCard extends StatelessWidget {
  const _TonightCard({required this.night});
  final int night;

  Future<void> _mark(BuildContext context, int rakaat) async {
    final t = TarawihTracker.instance;
    await t.mark(night, t.rakaat(night) == rakaat ? 0 : rakaat);
    if (t.prayed(night)) await WorshipReminders.tarawihDoneTonight();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final t = TarawihTracker.instance;
    final juz = TarawihTracker.juzForNight(night);
    final (first, last) = Mushaf.juzPages(juz);
    final prayed = t.rakaat(night);
    final lastTen = RamadanCalendar.isLastTen(night);
    return Container(
      padding: EdgeInsets.all(18.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(
          color: lastTen
              ? AppColors.secondary
              : AppColors.primary.withValues(alpha: 0.15),
          width: lastTen ? 1.5 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FaIcon(
                  FontAwesomeIcons.solidMoon,
                  color: AppColors.secondary,
                  size: 18.radius,
                ),
                SizedBox(width: 10.width),
                Text(
                  'تراويح ليلة ${_n(night)}',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontWeight: FontWeight.w800,
                    fontSize: 19.fontSize,
                    color: palette.text,
                  ),
                ),
              ],
            ),
            if (lastTen) ...[
              SizedBox(height: 6.height),
              Text(
                RamadanCalendar.isOddLastTen(night)
                    ? 'ليلة وترية من العشر الأواخر، تحرَّ فيها ليلة القدر: '
                          '«اللهم إنك عفوٌّ تحب العفو فاعفُ عني»'
                    : 'من العشر الأواخر، أكثر فيها من الدعاء والقيام.',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 14.fontSize,
                  height: 1.6,
                  color: AppColors.secondaryDark,
                ),
              ),
            ],
            SizedBox(height: 10.height),
            Text(
              'ورد الليلة: الجزء ${_n(juz)} (صفحة ${_n(first)} - ${_n(last)})',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 15.fontSize,
                color: palette.textSub,
              ),
            ),
            SizedBox(height: 12.height),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => openQuranRange(context, first, last),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: Size.fromHeight(46.radius),
                    ),
                    icon: const Icon(PhosphorIconsFill.books),
                    label: const Text('اقرأ الجزء'),
                  ),
                ),
                SizedBox(width: 10.width),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showJuzListenSheet(context, juz),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.fromHeight(46.radius),
                    ),
                    icon: const Icon(PhosphorIconsRegular.headphones),
                    label: const Text('استمع'),
                  ),
                ),
              ],
            ),
            Divider(height: 26.height, color: palette.divider),
            Text(
              prayed > 0
                  ? 'صلّيت ${_n(prayed)} ركعة، تقبّل الله ✓'
                  : 'هل صلّيت التراويح الليلة؟ اختر عدد الركعات:',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontWeight: FontWeight.w700,
                fontSize: 15.fontSize,
                color: prayed > 0 ? palette.primary : palette.text,
              ),
            ),
            SizedBox(height: 8.height),
            Wrap(
              spacing: 8.width,
              children: [
                for (final r in TarawihTracker.rakaatChoices)
                  ChoiceChip(
                    label: Text('${_n(r)} ركعة'),
                    selected: prayed == r,
                    showCheckmark: false,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontFamily: AppFonts.kitab,
                      color: prayed == r ? Colors.white : palette.text,
                    ),
                    onSelected: (_) => _mark(context, r),
                  ),
              ],
            ),
            SizedBox(height: 4.height),
            _TarawihReminderSwitch(),
          ],
        ),
      ),
    );
  }
}

class _TarawihReminderSwitch extends StatefulWidget {
  @override
  State<_TarawihReminderSwitch> createState() => _TarawihReminderSwitchState();
}

class _TarawihReminderSwitchState extends State<_TarawihReminderSwitch> {
  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: WorshipReminders.tarawihOn,
      activeThumbColor: AppColors.primary,
      title: const Text('تذكير بالتراويح بعد العشاء بنصف ساعة'),
      onChanged: (on) async {
        if (on) await NotificationService().requestPermissions();
        await WorshipReminders.setTarawihOn(on);
        await WorshipReminders.reschedule();
        if (mounted) setState(() {});
      },
    );
  }
}

/// The 30 nights: prayed ones filled, the last ten in gold, tap to change.
class _NightsGrid extends StatelessWidget {
  const _NightsGrid({required this.today});
  final int today;

  Future<void> _edit(BuildContext context, int night) async {
    final t = TarawihTracker.instance;
    final current = t.rakaat(night);
    final picked = await showDialog<int>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text('تراويح ليلة ${_n(night)}'),
        children: [
          for (final r in TarawihTracker.rakaatChoices)
            RadioListTile<int>(
              value: r,
              // ignore: deprecated_member_use
              groupValue: current,
              // ignore: deprecated_member_use
              onChanged: (v) => Navigator.pop(c, v),
              title: Text('${_n(r)} ركعة'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(c, 0),
            child: const Text('لم أصلِّها'),
          ),
        ],
      ),
    );
    if (picked != null) await t.mark(night, picked);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final t = TarawihTracker.instance;
    return Container(
      padding: EdgeInsets.all(16.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'ليالي التراويح',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontWeight: FontWeight.w800,
                  fontSize: 17.fontSize,
                  color: palette.text,
                ),
              ),
              const Spacer(),
              Text(
                '${_n(t.nightsPrayed)} ليلة • ${_n(t.totalRakaat)} ركعة',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 13.fontSize,
                  color: palette.textSub,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.height),
          GridView.count(
            crossAxisCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8.height,
            crossAxisSpacing: 8.width,
            children: [
              for (var night = 1; night <= 30; night++)
                _NightDot(
                  night: night,
                  prayed: t.prayed(night),
                  isToday: night == today,
                  future: night > today,
                  lastTen: RamadanCalendar.isLastTen(night),
                  onTap: night > today ? null : () => _edit(context, night),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NightDot extends StatelessWidget {
  const _NightDot({
    required this.night,
    required this.prayed,
    required this.isToday,
    required this.future,
    required this.lastTen,
    required this.onTap,
  });

  final int night;
  final bool prayed;
  final bool isToday;
  final bool future;
  final bool lastTen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = lastTen ? AppColors.secondary : AppColors.primary;
    return Semantics(
      button: onTap != null,
      label: 'ليلة $night${prayed ? '، صُلّيت' : ''}',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: prayed ? accent : Colors.transparent,
            border: Border.all(
              color: isToday
                  ? palette.text
                  : accent.withValues(alpha: future ? 0.25 : 0.6),
              width: isToday ? 2 : 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            _n(night),
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontWeight: FontWeight.w700,
              fontSize: 14.fontSize,
              color: prayed
                  ? Colors.white
                  : palette.text.withValues(alpha: future ? 0.4 : 1),
            ),
          ),
        ),
      ),
    );
  }
}

/// Today's checklist with points, the month's score and full days.
class _ChallengesCard extends StatelessWidget {
  const _ChallengesCard({required this.day});
  final int day;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ch = RamadanChallenges.instance;
    final today = ch.pointsOn(day);
    final max = RamadanChallenges.maxDailyPoints;
    final badges = <(String, bool)>[
      ('أول ختمة في رمضان', KhatmaService.instance.ramadanKhatmas >= 1),
      ('١٠ ليالٍ تراويح', TarawihTracker.instance.nightsPrayed >= 10),
      (
        'العشر الأواخر كاملة',
        () {
          for (var n = 21; n <= 30; n++) {
            if (!TarawihTracker.instance.prayed(n)) return false;
          }
          return true;
        }(),
      ),
      ('٧ أيام كاملة متتالية', ch.fullDaysStreak >= 7),
    ];
    return Container(
      padding: EdgeInsets.all(16.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FaIcon(
                  FontAwesomeIcons.trophy,
                  color: AppColors.secondary,
                  size: 18.radius,
                ),
                SizedBox(width: 10.width),
                Text(
                  'تحديات اليوم',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontWeight: FontWeight.w800,
                    fontSize: 17.fontSize,
                    color: palette.text,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_n(today)} / ${_n(max)}',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontWeight: FontWeight.w800,
                    fontSize: 16.fontSize,
                    color: AppColors.secondaryDark,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.height),
            Text(
              'مجموع نقاطك في رمضان: ${_n(ch.totalPoints())} • أيام كاملة متتالية: ${_n(ch.fullDaysStreak)}',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 13.fontSize,
                color: palette.textSub,
              ),
            ),
            SizedBox(height: 6.height),
            for (final c in RamadanChallenges.all)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: ch.isDone(c, day),
                activeColor: AppColors.primary,
                // Filled from the wird / tarawih trackers.
                onChanged: c.auto != null ? null : (_) => ch.toggle(c, day),
                title: Text(
                  c.title,
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 15.fontSize,
                    color: palette.text,
                  ),
                ),
                secondary: Text(
                  '+${_n(c.points)}',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondaryDark,
                  ),
                ),
              ),
            Divider(height: 20.height, color: palette.divider),
            Text(
              'الأوسمة',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontWeight: FontWeight.w700,
                fontSize: 15.fontSize,
                color: palette.text,
              ),
            ),
            SizedBox(height: 8.height),
            Wrap(
              spacing: 8.width,
              runSpacing: 8.height,
              children: [
                for (final (label, earned) in badges)
                  Chip(
                    avatar: Icon(
                      earned
                          ? PhosphorIconsRegular.medal
                          : PhosphorIconsRegular.lock,
                      size: 18.radius,
                      color: earned ? AppColors.secondaryDark : palette.textSub,
                    ),
                    label: Text(label),
                    backgroundColor: earned
                        ? AppColors.secondary.withValues(alpha: 0.18)
                        : palette.scaffold,
                    labelStyle: TextStyle(
                      fontFamily: AppFonts.kitab,
                      color: earned ? palette.text : palette.textSub,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
