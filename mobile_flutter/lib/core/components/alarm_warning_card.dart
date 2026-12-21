import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../services/prayer/alarm_health.dart';
import '../services/prayer/alarm_health_service.dart';
import '../utils/constant/app_colors.dart';
import '../utils/functions/responsive.dart';
import 'alarm_status_section.dart';

/// Dismissible warning on Home: shown only while prayer alarms are at risk.
class AlarmWarningCard extends StatelessWidget {
  const AlarmWarningCard({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = AlarmHealthService.instance;
    return ValueListenableBuilder<List<AlarmRisk>>(
      valueListenable: svc.risks,
      builder: (context, risks, _) {
        if (risks.isEmpty || !svc.showHomeWarning) {
          return const SizedBox.shrink();
        }
        final first = risks.first;
        final critical = first.isCritical;
        final color = critical ? AppColors.error : AppColors.secondaryDark;
        return Padding(
          padding: context.contentPadding(top: 12.height),
          child: Container(
            padding: EdgeInsetsDirectional.fromSTEB(
              14.width,
              10.height,
              6.width,
              10.height,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16.radius),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  PhosphorIconsRegular.warning,
                  color: color,
                  size: 24.radius,
                ),
                SizedBox(width: 10.width),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        risks.length > 1
                            ? '${first.title} (+${risks.length - 1})'
                            : first.title,
                        style: alarmTitleStyle(context),
                      ),
                      SizedBox(height: 2.height),
                      Text(first.body, style: alarmBodyStyle(context)),
                      if (first.action != AlarmAction.none)
                        TextButton(
                          onPressed: () => svc.perform(first),
                          style: alarmFixButtonStyle(),
                          child: Text(first.actionLabel),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'إخفاء',
                  icon: Icon(PhosphorIconsRegular.x, size: 20.radius),
                  onPressed: svc.dismissHomeWarning,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
