import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/services/notification/notification_services.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/services/worship/worship_reminders.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';

String _n(int v) => convertToArabic('$v');

/// "صفحة" / "حزب" / "جزء" wording for a daily amount in pages.
String wirdAmountLabel(int pages) => switch (pages) {
  1 => 'صفحة',
  2 => 'صفحتان',
  10 => 'حزب',
  20 => 'جزء',
  40 => 'جزءان',
  _ => '${_n(pages)} صفحات',
};

/// Daily amount, reminders and the reading position.
class WirdSettingsCard extends StatefulWidget {
  const WirdSettingsCard({
    super.key,
    required this.khatma,
    required this.surahs,
  });

  final KhatmaService khatma;
  final List<FullQuranModel> surahs;

  @override
  State<WirdSettingsCard> createState() => _WirdSettingsCardState();
}

class _WirdSettingsCardState extends State<WirdSettingsCard> {
  KhatmaService get _k => widget.khatma;

  String _time(int minutes) {
    final t = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return MaterialLocalizations.of(context).formatTimeOfDay(t);
  }

  Future<void> _toggleReminders(bool on) async {
    if (on) await NotificationService().requestPermissions();
    await WorshipReminders.setWirdOn(on);
    await WorshipReminders.reschedule();
    if (mounted) setState(() {});
  }

  Future<void> _pickTime(bool morning) async {
    final current = morning
        ? WorshipReminders.morningMinutes
        : WorshipReminders.eveningMinutes;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (t == null) return;
    final m = t.hour * 60 + t.minute;
    await WorshipReminders.setTimes(
      morning: morning ? m : null,
      evening: morning ? null : m,
    );
    await WorshipReminders.reschedule();
    if (mounted) setState(() {});
  }

  /// Start the current khatma at a juz (for someone already mid-mushaf).
  Future<void> _pickStart() async {
    final juz = await showDialog<int>(
      context: context,
      builder: (c) => SimpleDialog(
        title: const Text('ابدأ وردك من'),
        children: [
          SizedBox(
            height: 360.height,
            width: 300,
            child: ListView.builder(
              itemCount: 30,
              itemBuilder: (c, i) => ListTile(
                title: Text('الجزء ${_n(i + 1)}'),
                subtitle: Text('صفحة ${_n(Mushaf.juzStartPage[i])}'),
                onTap: () => Navigator.pop(c, i + 1),
              ),
            ),
          ),
        ],
      ),
    );
    if (juz == null) return;
    await _k.setNextPage(Mushaf.juzStartPage[juz - 1]);
  }

  Future<void> _restart() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('ختمة جديدة'),
        content: const Text(
          'ستبدأ من أول المصحف، وسيبقى عدد ختماتك السابقة محفوظًا.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('ابدأ'),
          ),
        ],
      ),
    );
    if (ok == true) await _k.restartKhatma();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = TextStyle(
      fontFamily: AppFonts.kitab,
      fontWeight: FontWeight.w700,
      fontSize: 16.fontSize,
      color: palette.text,
    );
    final remindersOn = WorshipReminders.wirdOn;
    return Container(
      padding: EdgeInsets.all(18.radius),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('مقدار الورد اليومي', style: label),
            SizedBox(height: 8.height),
            Wrap(
              spacing: 8.width,
              runSpacing: 8.height,
              children: [
                for (final p in KhatmaService.dailyChoices)
                  ChoiceChip(
                    label: Text(wirdAmountLabel(p)),
                    selected: p == _k.dailyPages,
                    showCheckmark: false,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontFamily: AppFonts.kitab,
                      color: p == _k.dailyPages ? Colors.white : palette.text,
                    ),
                    onSelected: (_) => _k.setDailyPages(p),
                  ),
              ],
            ),
            SizedBox(height: 6.height),
            Text(
              'بهذا المقدار تختم القرآن كل ${_n((Mushaf.pages / _k.dailyPages).ceil())} يوم تقريبًا',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 13.fontSize,
                color: palette.textSub,
              ),
            ),
            Divider(height: 28.height, color: palette.divider),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: remindersOn,
              onChanged: _toggleReminders,
              activeThumbColor: AppColors.primary,
              title: Text('تذكير بالورد', style: label),
              subtitle: Text(
                'صباحًا ومساءً، حتى تسجّل إتمام ورد اليوم',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 13.fontSize,
                  color: palette.textSub,
                ),
              ),
            ),
            if (remindersOn)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(true),
                      icon: const Icon(PhosphorIconsRegular.sun),
                      label: Text(
                        'صباحًا ${_time(WorshipReminders.morningMinutes)}',
                      ),
                    ),
                  ),
                  SizedBox(width: 10.width),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(false),
                      icon: const Icon(PhosphorIconsRegular.moonStars),
                      label: Text(
                        'مساءً ${_time(WorshipReminders.eveningMinutes)}',
                      ),
                    ),
                  ),
                ],
              ),
            Divider(height: 28.height, color: palette.divider),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: _pickStart,
                    icon: const Icon(PhosphorIconsRegular.flag),
                    label: const Text('ابدأ من جزء معيّن'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: _restart,
                    icon: const Icon(PhosphorIconsRegular.arrowCounterClockwise),
                    label: const Text('ختمة جديدة'),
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
