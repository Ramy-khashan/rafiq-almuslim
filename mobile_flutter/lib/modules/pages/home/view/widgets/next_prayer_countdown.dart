import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../../core/components/foreground_ticker.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/home_cubit.dart';

/// "Next prayer in hh:mm:ss". Ticks every second on its own; only this widget
/// rebuilds. Asks the cubit to advance when a prayer time is reached.
class NextPrayerCountdown extends StatefulWidget {
  const NextPrayerCountdown({super.key});

  @override
  State<NextPrayerCountdown> createState() => _NextPrayerCountdownState();
}

class _NextPrayerCountdownState extends State<NextPrayerCountdown>
    with ForegroundTickerMixin {
  static final intl.NumberFormat _two = intl.NumberFormat('00', 'ar');
  late final HomeCubit _cubit = HomeCubit.get(context);

  void _onNext() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _cubit.nextPrayer.addListener(_onNext);
  }

  @override
  void onForegroundTick() {
    _cubit.tick(); // also handles a day rollover while paused
    setState(() {});
  }

  @override
  void dispose() {
    _cubit.nextPrayer.removeListener(_onNext);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final next = _cubit.nextPrayer.value;
    if (next == null) return const SizedBox.shrink();
    var left = next.time.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;
    final h = _two.format(left.inHours);
    final m = _two.format(left.inMinutes % 60);
    final s = _two.format(left.inSeconds % 60);
    final style = AppTextStyles.titleSmall(context, color: Colors.white);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.width, vertical: 10.height),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16.radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(
            PhosphorIconsRegular.clock,
            color: Colors.white70,
            size: 20.radius,
          ),
          SizedBox(width: 8.width),
          Expanded(
            child: Text(
              'الصلاة القادمة: ${next.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '$h:$m:$s',
              style: style.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
