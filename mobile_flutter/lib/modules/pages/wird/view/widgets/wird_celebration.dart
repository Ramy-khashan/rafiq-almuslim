import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Congratulates the reader after a wird, with a special message (and the
/// khatma dua) when it completed a khatma.
Future<void> showWirdCelebration(BuildContext context, WirdResult r) {
  final palette = context.palette;
  String n(int v) => convertToArabic('$v');
  final title = r.finishedKhatma
      ? 'ما شاء الله، ختمت القرآن! 🎉'
      : 'تقبّل الله، أتممت وردك ✨';
  final body = r.finishedKhatma
      ? 'هذه ختمتك رقم ${n(r.khatmas)}. بدأت الختمة التالية من أول المصحف، '
            'واصل على بركة الله.\n\n'
            '«اللهم ارحمني بالقرآن، واجعله لي إمامًا ونورًا وهدًى ورحمة»'
      : 'قرأت ${n(r.pages)} ${r.pages == 1 ? 'صفحة' : 'صفحات'} اليوم، '
            'وهذا اليوم ${n(r.streak)} ${r.streak == 1 ? 'يوم' : 'أيام'} متواصلة. '
            '«أحبّ الأعمال إلى الله أدومها وإن قلّ».';
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: palette.surface,
      icon: Icon(
        r.finishedKhatma
            ? PhosphorIconsFill.trophy
            : PhosphorIconsFill.checkCircle,
        color: AppColors.secondary,
        size: 56.radius,
      ),
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppFonts.kitab,
          fontWeight: FontWeight.w700,
          fontSize: 20.fontSize,
          color: palette.text,
        ),
      ),
      content: Text(
        body,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppFonts.kitab,
          fontSize: 16.fontSize,
          height: 1.7,
          color: palette.text,
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('الحمد لله'),
        ),
      ],
      actionsAlignment: MainAxisAlignment.center,
    ),
  );
}
