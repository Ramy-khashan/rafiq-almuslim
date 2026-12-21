import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/home_cubit.dart';

/// Shown until a location is known: asks to enable prayer times.
class EnablePrayerTimes extends StatelessWidget {
  const EnablePrayerTimes({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.width, vertical: 14.height),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18.radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            PhosphorIconsRegular.mapPin,
            color: Colors.white70,
            size: 24.radius,
          ),
          SizedBox(width: 10.width),
          Expanded(
            child: Text(
              'إظهار أوقات الصلاة',
              style: AppTextStyles.titleSmall(context, color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: HomeCubit.get(context).getLocationAndPrayTime,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white24,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.radius),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 14.width,
                vertical: 8.height,
              ),
            ),
            child: Text(
              'تفعيل',
              style: AppTextStyles.titleSmall(
                context,
                color: Colors.white,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ).animate().fade(duration: 500.ms, delay: 300.ms);
  }
}

/// Under the prayer times while no location was shared: explains that the
/// times are Cairo's and offers to use the device location.
class DefaultLocationHint extends StatelessWidget {
  const DefaultLocationHint({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.width, vertical: 8.height),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14.radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            PhosphorIconsRegular.gpsSlash,
            color: Colors.white70,
            size: 20.radius,
          ),
          SizedBox(width: 8.width),
          Expanded(
            child: Text(
              'لم تشارك موقعك، لذلك يتم عرض مواقيت الصلاة حسب مدينة القاهرة',
              style: AppTextStyles.titleSmall(
                context,
                color: Colors.white,
              ).copyWith(fontSize: 12.fontSize, height: 1.4),
            ),
          ),
          SizedBox(width: 6.width),
          TextButton(
            onPressed: () => HomeCubit.get(context).updateLocation(),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white24,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.radius),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 10.width,
                vertical: 6.height,
              ),
            ),
            child: Text(
              'تحديد موقعي',
              style: AppTextStyles.titleSmall(
                context,
                color: Colors.white,
              ).copyWith(fontSize: 12.fontSize, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ).animate().fade(duration: 400.ms);
  }
}
