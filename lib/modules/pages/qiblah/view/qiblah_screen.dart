import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/loading_item.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/responsive.dart';
import 'mixins/location_status_mixin.dart';
import 'widgets/location_error_shape.dart';
import 'widgets/qiblah_compass.dart';

class QiblahScreen extends StatefulWidget {
  const QiblahScreen({super.key});

  @override
  State<QiblahScreen> createState() => _QiblahScreenState();
}

class _QiblahScreenState extends State<QiblahScreen> with LocationStatusMixin {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: 'القبلة',
        leadingIconColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : AppColors.primaryDark,
        titleStyle: TextStyle(
          fontSize: 30.fontSize,
          letterSpacing: 1.2,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.primaryDark,
          fontFamily: AppFonts.quran,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.width),
        child: StreamBuilder<LocationStatus>(
          stream: locationStatus,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return LocationErrorWidget(
                error: 'تعذّر تحديد حالة الموقع',
                callback: checkLocationStatus,
              );
            }
            final data = snapshot.data;
            if (data == null) return const LoadingItem();
            return _forStatus(data);
          },
        ),
      ),
    );
  }

  Widget _forStatus(LocationStatus data) {
    if (data.enabled != true) {
      return LocationErrorWidget(
        error: 'الرجاء تفعيل خدمة الموقع',
        callback: checkLocationStatus,
      );
    }
    switch (data.status) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return const QiblahCompass()
            .animate()
            .fade(duration: 500.ms)
            .scale(
              begin: const Offset(0.85, 0.85),
              end: const Offset(1.0, 1.0),
              duration: 500.ms,
              curve: Curves.easeOut,
            );
      case LocationPermission.denied:
        return LocationErrorWidget(
          error: 'تم رفض إذن الموقع',
          callback: checkLocationStatus,
        );
      case LocationPermission.deniedForever:
        return LocationErrorWidget(
          error: 'تم رفض إذن الموقع بشكل دائم',
          buttonLabel: 'فتح الإعدادات',
          callback: openAppSettingsAndRecheck,
        );
      default:
        return LocationErrorWidget(
          error: 'تعذّر الحصول على إذن الموقع',
          callback: checkLocationStatus,
        );
    }
  }
}
