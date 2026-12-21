import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../controller/home_cubit.dart';
import 'icon_circle_button.dart';

/// Hijri + Gregorian dates and the "update location" button.
class HeaderDates extends StatelessWidget {
  const HeaderDates({super.key});

  static final intl.DateFormat _gregorian = intl.DateFormat(
    "EEEE، d MMMM yyyy",
    "ar",
  );

  @override
  Widget build(BuildContext context) {
    final hijri = RamadanCalendar.hijri();
    final hijriStr = HijriCalendar.setLocal(
      "ar",
    ).format(hijri.hYear, hijri.hMonth, hijri.hDay, "dd MMMM yyyy");
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hijriStr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.dateCaption(context, color: Colors.white),
              ),
              Text(
                _gregorian.format(DateTime.now()),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyLarge(context, color: Colors.white),
              ),
            ],
          ),
        ),
        BlocSelector<HomeCubit, HomeState, bool>(
          selector: (s) => s.hasTimes,
          builder: (context, hasTimes) => hasTimes
              ? IconCircleButton(
                  icon: PhosphorIconsRegular.crosshair,
                  onTap: HomeCubit.get(context).updateLocation,
                  tooltip: 'تحديث الموقع',
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
