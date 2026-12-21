import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/qiblah_cubit.dart';
import '../../controller/qiblah_math.dart';

/// Header-gradient panel: qiblah bearing, distance to the Kaaba and the
/// compass accuracy. Same look as the tasbih counter panel.
class QiblahInfoPanel extends StatelessWidget {
  const QiblahInfoPanel({super.key, this.rounded = true, this.topInset = 0});

  /// Rounded bottom corners only (portrait header style) vs. all corners.
  final bool rounded;

  /// Space reserved for the app bar drawn over the panel.
  final double topInset;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QiblahCubit, QiblahState>(
      buildWhen: (a, b) =>
          a.qiblah?.round() != b.qiblah?.round() ||
          a.distanceKm?.round() != b.distanceKm?.round() ||
          _accuracyLabel(a) != _accuracyLabel(b),
      builder: (context, s) {
        final q = s.qiblah;
        return Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                16.width,
                topInset + 12.height,
                16.width,
                22.height,
              ),
              decoration: BoxDecoration(
                gradient: context.palette.header,
                borderRadius: rounded
                    ? BorderRadius.vertical(bottom: Radius.circular(36.radius))
                    : BorderRadius.circular(28.radius),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _Stat(
                      icon: PhosphorIconsFill.compass,
                      label: 'اتجاه القبلة',
                      value: q == null
                          ? '—'
                          : '${convertToArabic(q.round().toString())}°',
                      caption: q == null
                          ? 'جارٍ تحديد موقعك'
                          : 'من الشمال · ${QiblahMath.cardinal(q)}',
                    ),
                    const _Divider(),
                    _Stat(
                      icon: PhosphorIconsFill.mosque,
                      label: 'المسافة إلى الكعبة',
                      value: _distance(s.distanceKm),
                      caption: s.distanceKm == null ? 'جارٍ الحساب' : 'تقريبًا',
                    ),
                    const _Divider(),
                    _Stat(
                      icon: PhosphorIconsRegular.target,
                      label: 'دقة البوصلة',
                      value: _accuracyLabel(s),
                      caption: s.compassAccuracy == null
                          ? 'حرّك الهاتف ∞'
                          : '±${convertToArabic(s.compassAccuracy!.round().toString())}°',
                    ),
                  ],
                ),
              ),
            )
            .animate()
            .fade(duration: 500.ms)
            .slideY(begin: -0.1, end: 0, duration: 500.ms);
      },
    );
  }

  static String _distance(double? km) {
    if (km == null) return '—';
    if (km < 1) return '${convertToArabic((km * 1000).round().toString())} م';
    return '${convertToArabic(NumberFormat('#,##0').format(km.round()))} كم';
  }

  static String _accuracyLabel(QiblahState s) {
    if (!s.hasHeading) return '—';
    final a = s.compassAccuracy;
    if (a == null) return 'منخفضة';
    if (a <= 15) return 'عالية';
    if (a <= 30) return 'متوسطة';
    return 'منخفضة';
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.secondaryLight, size: 22.radius),
          SizedBox(height: 6.height),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 12.fontSize,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 2.height),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 22.fontSize,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 11.fontSize,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 6.width, vertical: 6.height),
    child: VerticalDivider(
      width: 1,
      thickness: 1,
      color: Colors.white.withValues(alpha: 0.2),
    ),
  );
}
