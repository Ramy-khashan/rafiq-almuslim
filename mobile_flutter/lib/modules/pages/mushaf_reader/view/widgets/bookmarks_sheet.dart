import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/mushaf_reader_cubit.dart';
import '../mushaf_reader_screen.dart';

/// Bottom sheet with the saved bookmarks: open one or delete it.
void showBookmarksSheet(
  BuildContext context,
  MushafReaderCubit cubit,
  List<FullQuranModel> surahs,
) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.palette.card,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: kMaxContentWidth,
      maxHeight: MediaQuery.sizeOf(context).height * 0.7,
    ),
    builder: (ctx) {
      final marks = cubit.state.bookmarks;
      if (marks.isEmpty) {
        return SizedBox(
          height: 160.height,
          child: Center(
            child: Text(
              'لا توجد علامات محفوظة',
              style: TextStyle(
                fontSize: 18.fontSize,
                color: ctx.palette.textSub,
              ),
            ),
          ),
        );
      }
      return SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: marks.length,
          itemBuilder: (ctx, i) {
            final p = marks[i];
            return ListTile(
              leading: const Icon(
                PhosphorIconsFill.bookmarkSimple,
                color: AppColors.primary,
              ),
              title: Text(
                'صفحة ${convertToArabic(p.toString())}',
                style: TextStyle(color: ctx.palette.text),
              ),
              trailing: IconButton(
                tooltip: 'حذف',
                icon: const Icon(PhosphorIconsRegular.trash),
                onPressed: () {
                  cubit.toggleBookmark(p);
                  Navigator.pop(ctx);
                },
              ),
              onTap: () {
                Navigator.pop(ctx);
                MushafReaderScreen.openAtPage(
                  context,
                  surahs,
                  p,
                  replace: true,
                );
              },
            );
          },
        ),
      );
    },
  );
}
