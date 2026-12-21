import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/components/list_entry_card.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';

/// One azkar / dua category, with an icon for its topic.
class AzkarTile extends StatelessWidget {
  const AzkarTile({
    super.key,
    required this.index,
    required this.id,
    required this.title,
    this.maxLines,
  });

  final int index;
  final int id;
  final String title;

  /// Limit for fixed-height grid cells; null in the list.
  final int? maxLines;

  /// Topic icon from words in the category title; hands in dua otherwise.
  static FaIconData iconFor(String title) {
    bool has(List<String> words) => words.any(title.contains);
    if (has(['أذكار المساء'])) return FontAwesomeIcons.solidMoon;
    if (has(['الصباح', 'المساء', 'الاستيقاظ'])) {
      return FontAwesomeIcons.solidSun;
    }
    if (has(['النوم', 'الليل', 'تقلب', 'الفزع', 'الرؤيا', 'الحلم'])) {
      return FontAwesomeIcons.solidMoon;
    }
    // Before prayer words: «الدعاء للميت في الصلاة عليه» is about the deceased.
    if (has([
      'المريض',
      'للمريض',
      'الميت',
      'للميت',
      'للفرط',
      'المحتضر',
      'الجنازة',
      'القبر',
      'القبور',
      'التعزية',
      'مصيبة',
    ])) {
      return FontAwesomeIcons.handHoldingHeart;
    }
    if (has(['المسجد', 'الآذان', 'الأذان'])) return FontAwesomeIcons.mosque;
    if (has([
      'الصلاة',
      'الاستفتاح',
      'الركوع',
      'السجود',
      'سجود',
      'التشهد',
      'الوتر',
      'السلام من',
      'الاستخارة',
      'الجلسة',
    ])) {
      return FontAwesomeIcons.personPraying;
    }
    if (has(['الوضوء', 'الخلاء'])) return FontAwesomeIcons.droplet;
    if (has(['الثوب', 'ثوبا', 'ثوبه'])) return FontAwesomeIcons.shirt;
    if (has(['المنزل', 'البيت'])) return FontAwesomeIcons.solidHouse;
    if (has(['السفر', 'المسافر', 'الركوب', 'الدابة', 'القرية'])) {
      return FontAwesomeIcons.planeDeparture;
    }
    if (has(['الطعام', 'الأكل', 'الصائم', 'أفطر', 'الإفطار', 'الشراب'])) {
      return FontAwesomeIcons.utensils;
    }
    if (has(['المطر', 'الريح', 'الرعد', 'الاستسقاء', 'الهلال'])) {
      return FontAwesomeIcons.cloudRain;
    }
    if (has(['الهم', 'الحزن', 'الكرب', 'الغضب', 'الدين', 'الوسوسة'])) {
      return FontAwesomeIcons.solidHeart;
    }
    if (has(['المجلس', 'الزواج', 'المولود', 'الناس'])) {
      return FontAwesomeIcons.peopleGroup;
    }
    if (has(['الحج', 'العمرة', 'الكعبة', 'الطواف', 'الصفا'])) {
      return FontAwesomeIcons.kaaba;
    }
    return FontAwesomeIcons.handsPraying;
  }

  @override
  Widget build(BuildContext context) {
    return ListEntryCard(
      index: index,
      icon: iconFor(title),
      title: title,
      maxLines: maxLines,
      onTap: () => RouterHandler.navigate(
        context,
        AppRouterKeys.azkarDetails,
        extra: AzkarDetailsArgs(id: id, title: title),
      ),
    );
  }
}
