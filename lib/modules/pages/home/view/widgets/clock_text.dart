import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../../core/components/foreground_ticker.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';

/// Header clock. Owns its own foreground ticker so only this widget rebuilds,
/// and only when the minute changes.
class ClockText extends StatefulWidget {
  const ClockText({super.key});

  @override
  State<ClockText> createState() => _ClockTextState();
}

class _ClockTextState extends State<ClockText> with ForegroundTickerMixin {
  static final intl.DateFormat _format = intl.DateFormat.jm("ar");
  DateTime _now = DateTime.now();

  @override
  void onForegroundTick() {
    final n = DateTime.now();
    if (n.minute != _now.minute || n.hour != _now.hour) {
      setState(() => _now = n);
    } else {
      _now = n;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        _format.format(_now).trim(),
        style: AppTextStyles.clockDisplay(context, color: Colors.white),
      ),
    );
  }
}
