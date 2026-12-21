import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/services/worship/islamic_occasions.dart';
import '../../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/constant/storage_key.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/shared_preferance_utils.dart';
import '../../../home/view/widgets/section_title.dart' show kHomeMaxWidth;
import '../../../ramadan/view/widgets/ramadan_decor.dart';
import 'occasion_decor.dart';

/// The verse shown on the home page and splash for [o] (null: the usual one).
String? occasionVerse(Occasion? o) => IslamicOccasions.verse(o);

/// Home card for an occasion other than Ramadan (Eid, Arafah, ...).
class OccasionHomeCard extends StatelessWidget {
  const OccasionHomeCard({super.key, required this.today});

  final OccasionDay today;

  @override
  Widget build(BuildContext context) {
    final o = today.occasion;
    return Padding(
      padding: context.contentPadding(top: 14.height, maxWidth: kHomeMaxWidth),
      child: OccasionBanner(
        occasion: o,
        title: o.isEid ? 'عيد ${o.label} مبارك' : o.label,
        subtitle: IslamicOccasions.greeting(o, RamadanCalendar.hijri().hYear),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: () =>
                RouterHandler.navigate(context, AppRouterKeys.occasions),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: RamadanColors.night,
            ),
            icon: Icon(
              o.isEid ? PhosphorIconsRegular.confetti : PhosphorIconsFill.sparkle,
            ),
            label: Text(
              o.isEid ? 'صلاة العيد والتكبير والسنن' : 'سنن ${o.label}',
              style: const TextStyle(fontFamily: AppFonts.kitab),
            ),
          ),
        ),
      ),
    );
  }
}

/// Greets the user once a year on each occasion (every time in preview).
Future<void> maybeGreetOccasion(BuildContext context, Occasion o) async {
  if (o == Occasion.ramadan) return maybeGreetRamadan(context);
  final year = RamadanCalendar.hijri().hYear;
  final key = StorageKey.occasionGreeted(o.name);
  if (RamadanCalendar.previewOccasion.isEmpty &&
      PreferenceUtils.getInt(key) == year) {
    return;
  }
  await PreferenceUtils.setInt(key, year);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (c) => Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.radius),
      ),
      child: OccasionBanner(
        occasion: o,
        title: o.isEid ? 'عيد ${o.label} مبارك' : o.label,
        subtitle: IslamicOccasions.greeting(o, year),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              IslamicOccasions.virtue(o),
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 15.fontSize,
                height: 1.7,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 14.height),
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                RouterHandler.navigate(context, AppRouterKeys.occasions);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: RamadanColors.night,
              ),
              child: Text(o.isEid ? 'سنن العيد' : 'اعرف أكثر'),
            ),
          ],
        ),
      ),
    ),
  );
}
