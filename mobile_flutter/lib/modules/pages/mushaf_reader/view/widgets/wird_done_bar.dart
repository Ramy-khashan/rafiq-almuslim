import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/services/worship/worship_reminders.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../wird/view/widgets/wird_celebration.dart';
import '../../controller/mushaf_reader_cubit.dart';

/// Bottom bar while reading the wird: where the reader is in it and the
/// "أتممت الورد" confirmation (highlighted on the last page).
class WirdDoneBar extends StatelessWidget {
  const WirdDoneBar({super.key});

  Future<void> _done(BuildContext context, MushafReaderCubit cubit) async {
    final result = await KhatmaService.instance.complete((
      cubit.firstPage,
      cubit.lastPage,
    ));
    await WorshipReminders.wirdDoneToday();
    if (!context.mounted) return;
    await showWirdCelebration(context, result);
    if (context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = MushafReaderCubit.get(context);
    final palette = context.palette;
    return BlocSelector<MushafReaderCubit, MushafReaderState, int>(
      selector: (s) => s.selectedPage,
      builder: (context, page) {
        final i = page - cubit.firstPage + 1;
        final last = page >= cubit.lastPage;
        return Material(
          color: palette.surface,
          elevation: 8,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16.width,
                8.height,
                16.width,
                8.height,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'الورد: صفحة ${convertToArabic('$i')} من ${convertToArabic('${cubit.pageCount}')}',
                          style: TextStyle(
                            fontFamily: AppFonts.kitab,
                            fontSize: 15.fontSize,
                            fontWeight: FontWeight.w700,
                            color: palette.text,
                          ),
                        ),
                        SizedBox(height: 6.height),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: i / cubit.pageCount,
                            minHeight: 6.height,
                            color: AppColors.secondary,
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.width),
                  FilledButton.icon(
                    onPressed: () => _done(context, cubit),
                    style: FilledButton.styleFrom(
                      backgroundColor: last
                          ? AppColors.secondaryDark
                          : AppColors.primary,
                      minimumSize: Size(0, 46.radius),
                    ),
                    icon: const Icon(PhosphorIconsBold.check),
                    label: Text(
                      'أتممت الورد',
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.fontSize,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
