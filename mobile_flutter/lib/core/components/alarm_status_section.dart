import 'dart:io';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../services/prayer/alarm_health.dart';
import '../services/prayer/alarm_health_service.dart';
import '../services/prayer/system_channel.dart';
import '../utils/constant/app_colors.dart';
import '../utils/constant/app_fonts.dart';
import '../utils/constant/storage_key.dart';
import '../models/color_model.dart';
import '../utils/functions/responsive.dart';
import '../utils/functions/shared_preferance_utils.dart';

// Built once: DateFormat construction parses the pattern.
final intl.DateFormat _dateTimeFormat = intl.DateFormat(
  'EEEE d MMMM، h:mm a',
  'ar',
);
final intl.DateFormat _dayFormat = intl.DateFormat('EEEE d MMMM', 'ar');

String _fmt(DateTime d) => _dateTimeFormat.format(d);
String _fmtDay(DateTime d) => _dayFormat.format(d);

/// Shared text / button styles of the alarm health UI.
TextStyle alarmTitleStyle(BuildContext context) => TextStyle(
  fontFamily: AppFonts.arabic,
  fontSize: 15.fontSize,
  fontWeight: FontWeight.w700,
  color: context.palette.text,
);

TextStyle alarmBodyStyle(BuildContext context) => TextStyle(
  fontFamily: AppFonts.kitab,
  fontSize: 12.5.fontSize,
  color: context.palette.textSub,
);

ButtonStyle alarmFixButtonStyle() => TextButton.styleFrom(
  padding: EdgeInsets.zero,
  minimumSize: Size(0, 32.height),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

/// Settings block: every current risk with its fix button, when the alarms
/// were last (re)scheduled, until when they are scheduled, and the OEM tip.
class AlarmStatusSection extends StatefulWidget {
  const AlarmStatusSection({super.key});

  @override
  State<AlarmStatusSection> createState() => _AlarmStatusSectionState();
}

class _AlarmStatusSectionState extends State<AlarmStatusSection> {
  @override
  void initState() {
    super.initState();
    AlarmHealthService.instance.refresh(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final svc = AlarmHealthService.instance;
    return ValueListenableBuilder<List<AlarmRisk>>(
      valueListenable: svc.risks,
      builder: (context, risks, _) {
        final snap = svc.snapshot.value;
        final sub = alarmBodyStyle(context);
        final lines = <Widget>[];
        if (snap?.alertsEnabled != true) {
          lines.add(Text('فعّل تنبيهًا ليظهر هنا حال الجدولة.', style: sub));
        } else if (risks.isEmpty) {
          lines.add(
            Row(
              children: [
                Icon(
                  PhosphorIconsFill.checkCircle,
                  color: AppColors.success,
                  size: 18.radius,
                ),
                SizedBox(width: 8.width),
                Flexible(child: Text('التنبيهات تعمل بشكل سليم', style: sub)),
              ],
            ),
          );
        }
        for (final r in risks) {
          lines.add(_RiskRow(risk: r, onFix: () => svc.perform(r)));
        }
        final through = snap?.scheduledThrough;
        if (through != null) {
          lines.add(
            Text('تنبيهات الصلاة مجدولة حتى ${_fmtDay(through)}', style: sub),
          );
        }
        final sched = snap?.lastScheduleAt;
        if (sched != null) {
          lines.add(Text('آخر جدولة: ${_fmt(sched)}', style: sub));
        }
        final refreshed = snap?.lastRefreshAt;
        if (refreshed != null) {
          lines.add(Text('آخر تحديث للمواقيت: ${_fmt(refreshed)}', style: sub));
        }
        final worker = snap?.lastWorkerRunAt;
        if (Platform.isAndroid) {
          lines.add(
            Text(
              worker == null
                  ? 'الخدمة الخلفية: لم تعمل بعد'
                  : 'آخر تشغيل للخدمة الخلفية: ${_fmt(worker)}',
              style: sub,
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.all(14.width),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final w in lines)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.height),
                  child: w,
                ),
              if (Platform.isAndroid)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => showOemTipDialog(context, force: true),
                    icon: Icon(PhosphorIconsRegular.deviceMobile, size: 18.radius),
                    label: const Text('نصائح لمنع إيقاف التطبيق'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RiskRow extends StatelessWidget {
  final AlarmRisk risk;
  final VoidCallback onFix;
  const _RiskRow({required this.risk, required this.onFix});

  @override
  Widget build(BuildContext context) {
    final color = risk.isCritical ? AppColors.error : AppColors.secondaryDark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(PhosphorIconsRegular.warning, color: color, size: 20.radius),
        SizedBox(width: 8.width),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(risk.title, style: alarmTitleStyle(context)),
              Text(risk.body, style: alarmBodyStyle(context)),
              if (risk.action != AlarmAction.none)
                TextButton(
                  onPressed: onFix,
                  style: alarmFixButtonStyle(),
                  child: Text(risk.actionLabel),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Vendor autostart / protected-apps tip, Android only. Shown once unless
/// [force]; only for manufacturers known to kill background apps.
Future<void> showOemTipDialog(
  BuildContext context, {
  bool force = false,
}) async {
  if (!Platform.isAndroid) return;
  if (!force && PreferenceUtils.getBool(StorageKey.oemTipShown)) return;
  final maker = await SystemChannel.manufacturer();
  if (!force && !isAggressiveOem(maker)) return;
  if (!force) await PreferenceUtils.setBool(StorageKey.oemTipShown, true);
  if (!context.mounted) return;
  final open = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('حتى لا يتوقف التنبيه'),
      content: SingleChildScrollView(child: Text(oemTipText(maker))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('إغلاق'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('فتح الإعدادات'),
        ),
      ],
    ),
  );
  if (open == true) await SystemChannel.openAutostartSettings();
}
