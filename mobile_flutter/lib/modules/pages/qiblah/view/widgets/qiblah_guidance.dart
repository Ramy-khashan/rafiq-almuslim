import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/qiblah_cubit.dart';

/// "Turn right 23°" / "You are facing the qiblah", the calibration warning
/// and a usage tip.
class QiblahGuidance extends StatelessWidget {
  const QiblahGuidance({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QiblahCubit, QiblahState>(
      buildWhen: (a, b) =>
          a.offset?.round() != b.offset?.round() ||
          a.aligned != b.aligned ||
          a.needsCalibration != b.needsCalibration,
      builder: (context, s) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DirectionCard(state: s),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: s.needsCalibration
                ? Padding(
                    padding: EdgeInsets.only(top: 10.height),
                    child: const _CalibrationBanner(),
                  )
                : const SizedBox(width: double.infinity),
          ),
          SizedBox(height: 10.height),
          Text(
            'ضع الهاتف مستويًا وبعيدًا عن المعادن والأجهزة الكهربائية',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 12.fontSize,
              color: context.palette.textSub,
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionCard extends StatelessWidget {
  const _DirectionCard({required this.state});

  final QiblahState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final off = state.offset;
    final aligned = state.aligned;

    final IconData icon;
    final String title;
    final String subtitle;
    if (off == null) {
      icon = PhosphorIconsRegular.crosshair;
      title = state.hasHeading ? 'جارٍ تحديد موقعك' : 'جارٍ قراءة البوصلة';
      subtitle = 'لحظات وتظهر القبلة على البوصلة';
    } else if (aligned) {
      icon = PhosphorIconsFill.checkCircle;
      title = 'أنت الآن باتجاه القبلة';
      subtitle = 'تقبّل الله منك';
    } else {
      final deg = convertToArabic(off.abs().round().toString());
      icon = off > 0 ? PhosphorIconsRegular.arrowClockwise : PhosphorIconsRegular.arrowCounterClockwise;
      title = off > 0 ? 'استدر يمينًا $deg°' : 'استدر يسارًا $deg°';
      subtitle = 'حتى يلتقي المؤشر الذهبي بالكعبة';
    }

    final accent = aligned ? AppColors.success : palette.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.width, vertical: 12.height),
      decoration: BoxDecoration(
        color: aligned ? AppColors.success : palette.card,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: aligned ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.radius,
            height: 44.radius,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: aligned
                  ? Colors.white.withValues(alpha: 0.2)
                  : palette.primaryBg,
            ),
            child: Icon(
              icon,
              color: aligned ? Colors.white : palette.primary,
              size: 26.radius,
            ),
          ),
          SizedBox(width: 12.width),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 18.fontSize,
                    fontWeight: FontWeight.w800,
                    color: aligned ? Colors.white : palette.text,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 13.fontSize,
                    color: aligned ? Colors.white70 : palette.textSub,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalibrationBanner extends StatelessWidget {
  const _CalibrationBanner();

  @override
  Widget build(BuildContext context) {
    final fg = context.isDarkTheme
        ? AppColors.secondaryLight
        : const Color(0xFF8A5A00);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.width, vertical: 10.height),
      decoration: BoxDecoration(
        color: context.isDarkTheme
            ? AppColors.secondary.withValues(alpha: 0.12)
            : AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(16.radius),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(PhosphorIconsRegular.infinity, color: fg, size: 24.radius),
          SizedBox(width: 10.width),
          Expanded(
            child: Text(
              'البوصلة تحتاج معايرة: حرّك الهاتف في الهواء على شكل ∞ عدة مرات',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 13.fontSize,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
