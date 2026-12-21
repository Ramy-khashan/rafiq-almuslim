import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// The app is a sadaqah jariyah on behalf of the developer's late father.
class DedicationCard extends StatelessWidget {
  const DedicationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDarkTheme;
    final gold = dark ? AppColors.secondaryLight : AppColors.secondaryDark;

    TextStyle style(double size, Color color, {FontWeight? weight}) =>
        TextStyle(
          fontFamily: AppFonts.kitab,
          fontSize: size.fontSize,
          fontWeight: weight,
          height: 1.7,
          color: color,
        );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.width, 24.height, 20.width, 20.height),
      decoration: BoxDecoration(
        gradient: palette.verse,
        borderRadius: BorderRadius.circular(20.radius),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: dark ? 0.08 : 0.12),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.radius),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.goldGradient,
            ),
            child: Icon(
              PhosphorIconsRegular.handHeart,
              color: Colors.white,
              size: 26.radius,
            ),
          ),
          SizedBox(height: 12.height),
          Text('صدقة جارية', style: style(20, gold, weight: FontWeight.w800)),
          SizedBox(height: 8.height),
          Text(
            'هذا التطبيق صدقة جارية على روح والدي رحمه الله، '
            'أسأل الله أن يجعله في ميزان حسناته، وأن ينير قبره '
            'ويجعله روضة من رياض الجنة.',
            textAlign: TextAlign.center,
            style: style(15, palette.text, weight: FontWeight.w600),
          ),
          SizedBox(height: 12.height),
          Text(
            'اللهم اغفر له وارحمه، وعافه واعف عنه، وأكرم نزله، ووسع مدخله، '
            'واغسله بالماء والثلج والبرد، واجمعنا به في الفردوس الأعلى.',
            textAlign: TextAlign.center,
            style: style(14, palette.primary),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.height),
            child: Divider(
              color: AppColors.secondary.withValues(alpha: 0.35),
              indent: 40.width,
              endIndent: 40.width,
            ),
          ),
          Text(
            '«إذا مات الإنسان انقطع عنه عمله إلا من ثلاثة: إلا من صدقة جارية، '
            'أو علم ينتفع به، أو ولد صالح يدعو له» رواه مسلم',
            textAlign: TextAlign.center,
            style: style(12.5, palette.textSub),
          ),
          SizedBox(height: 10.height),
          Text(
            'لا تنسوه من صالح دعائكم 🤍',
            textAlign: TextAlign.center,
            style: style(14, gold, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
