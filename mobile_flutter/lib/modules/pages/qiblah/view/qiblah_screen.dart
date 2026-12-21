import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/loading_item.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/qiblah_cubit.dart';
import 'widgets/location_error_shape.dart';
import 'widgets/qiblah_compass.dart';
import 'widgets/qiblah_guidance.dart';
import 'widgets/qiblah_info_panel.dart';

class QiblahScreen extends StatelessWidget {
  const QiblahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QiblahCubit()..start(),
      child: const _QiblahView(),
    );
  }
}

class _QiblahView extends StatelessWidget {
  const _QiblahView();

  @override
  Widget build(BuildContext context) {
    final ready = context.select<QiblahCubit, bool>(
      (c) => c.state.status == QiblahStatus.ready,
    );
    final showPanelUnderBar = ready && !context.isLandscape;
    return Scaffold(
      extendBodyBehindAppBar: showPanelUnderBar,
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: 'القبلة',
        leadingIconColor: context.isDarkTheme
            ? Colors.white
            : context.isLandscape
            ? AppColors.primaryDark
            : Colors.white,
        titleStyle: TextStyle(
          fontSize: 30.fontSize,
          letterSpacing: 1.2,
          color: context.isDarkTheme
              ? Colors.white
              : context.isLandscape
              ? AppColors.primaryDark
              : Colors.white,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: BlocListener<QiblahCubit, QiblahState>(
        listenWhen: (a, b) => !a.aligned && b.aligned,
        listener: (_, _) => HapticFeedback.heavyImpact(),
        child: BlocBuilder<QiblahCubit, QiblahState>(
          buildWhen: (a, b) => a.status != b.status,
          builder: (context, s) => switch (s.status) {
            QiblahStatus.loading => const LoadingItem(),
            QiblahStatus.ready => const _CompassLayout(),
            _ => _ErrorView(status: s.status),
          },
        ),
      ),
    );
  }
}

class _CompassLayout extends StatelessWidget {
  const _CompassLayout();

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom + 16.height;
    if (context.isLandscape) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16.width,
            12.height,
            16.width,
            12.height,
          ),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const QiblahInfoPanel(rounded: false),
                      SizedBox(height: 12.height),
                      const QiblahGuidance(),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 16.width),
              const Expanded(child: QiblahCompass()),
            ],
          ),
        ),
      );
    }

    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight;
    return Column(
      children: [
        QiblahInfoPanel(topInset: topInset),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 20.width,
              vertical: 16.height,
            ),
            child: const QiblahCompass()
                .animate()
                .fade(duration: 500.ms)
                .scale(
                  begin: const Offset(0.85, 0.85),
                  end: const Offset(1, 1),
                  duration: 500.ms,
                  curve: Curves.easeOut,
                ),
          ),
        ),
        Padding(
          padding: context
              .contentPadding(bottom: bottom)
              .add(EdgeInsets.symmetric(horizontal: 16.width)),
          child: const QiblahGuidance(),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.status});

  final QiblahStatus status;

  @override
  Widget build(BuildContext context) {
    final cubit = QiblahCubit.get(context);
    return switch (status) {
      QiblahStatus.serviceDisabled => LocationErrorWidget(
        icon: PhosphorIconsRegular.gpsSlash,
        title: 'خدمة الموقع متوقفة',
        message: 'فعّل الموقع (GPS) لنحسب اتجاه القبلة بدقة من مكانك.',
        buttonLabel: 'تفعيل الموقع',
        buttonIcon: PhosphorIconsFill.mapPin,
        callback: cubit.openLocationSettings,
      ),
      QiblahStatus.permissionDenied => LocationErrorWidget(
        icon: PhosphorIconsRegular.gpsSlash,
        title: 'نحتاج إذن الموقع',
        message:
            'يُستخدم موقعك لحساب اتجاه القبلة فقط، ولا يتم حفظه أو مشاركته.',
        buttonLabel: 'السماح بالوصول',
        buttonIcon: PhosphorIconsBold.check,
        callback: cubit.start,
      ),
      QiblahStatus.permissionDeniedForever => LocationErrorWidget(
        icon: PhosphorIconsRegular.gpsSlash,
        title: 'تم رفض إذن الموقع',
        message: 'افتح إعدادات التطبيق واسمح بالوصول إلى الموقع ثم عُد هنا.',
        buttonLabel: 'فتح الإعدادات',
        buttonIcon: PhosphorIconsFill.gear,
        callback: cubit.openAppSettings,
      ),
      QiblahStatus.sensorUnavailable => const LocationErrorWidget(
        icon: PhosphorIconsRegular.compass,
        title: 'البوصلة غير متوفرة',
        message: 'جهازك لا يحتوي على مستشعر بوصلة (مغناطيسي).',
      ),
      _ => LocationErrorWidget(
        icon: PhosphorIconsRegular.warningCircle,
        title: 'تعذّر تشغيل البوصلة',
        message: 'حدث خطأ أثناء قراءة المستشعرات أو الموقع.',
        buttonLabel: 'إعادة المحاولة',
        callback: cubit.start,
      ),
    };
  }
}
