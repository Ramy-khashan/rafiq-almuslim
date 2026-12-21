import 'dart:io';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';

import '../services/prayer/alarm_health_service.dart';
import '../services/prayer/system_channel.dart';
import '../utils/constant/storage_key.dart';
import '../utils/functions/shared_preferance_utils.dart';
import 'alarm_status_section.dart';

/// Asks for "Unrestricted" battery usage while Android may stop the prayer
/// alerts (battery optimisation on, or usage set to "Restricted").
///
/// Shown when an alert is switched on ([force]) and at most once a day on
/// launch while alerts are on, until the app is unrestricted.
class BatteryPrompt {
  BatteryPrompt._();

  static const Duration _launchInterval = Duration(days: 1);

  static Future<void> show(BuildContext context, {bool force = false}) async {
    if (!Platform.isAndroid) return;
    final health = AlarmHealthService.instance;
    if (!force) {
      if (!AlarmHealthService.alertsEnabled) return;
      final last = PreferenceUtils.getInt(StorageKey.batteryPromptAt);
      final since = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(last),
      );
      if (since < _launchInterval) return;
    }
    if (!await health.batteryLimited()) return;
    await PreferenceUtils.setInt(
      StorageKey.batteryPromptAt,
      DateTime.now().millisecondsSinceEpoch,
    );
    final restricted = await SystemChannel.backgroundRestricted() == true;
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(PhosphorIconsRegular.batteryWarning, size: 32),
        title: const Text('ضمان وصول تنبيهات الصلاة'),
        content: Text(
          restricted
              ? 'استخدام البطارية للتطبيق مضبوط على "مقيّد"، لذلك يوقف النظام '
                    'التطبيق في الخلفية ولن تصل تنبيهات الصلاة والأذكار.\n\n'
                    'اضغط "السماح" ثم اختر "غير مقيّد" (Unrestricted).'
              : 'حتى تصل تنبيهات الصلاة والأذكار في وقتها مع إغلاق التطبيق، '
                    'اسمح للتطبيق بالعمل في الخلفية دون قيود توفير البطارية '
                    '("غير مقيّد").',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('لاحقًا'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('السماح'),
          ),
        ],
      ),
    );
    if (ok == true) await health.requestUnrestricted();
    await health.refresh(force: true);
    if (context.mounted) await showOemTipDialog(context);
  }
}

/// Runs the launch-time [BatteryPrompt] once after the first frame.
class BatteryPromptOnLaunch extends StatefulWidget {
  const BatteryPromptOnLaunch({super.key, required this.child});

  final Widget child;

  @override
  State<BatteryPromptOnLaunch> createState() => _BatteryPromptOnLaunchState();
}

class _BatteryPromptOnLaunchState extends State<BatteryPromptOnLaunch> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) BatteryPrompt.show(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
