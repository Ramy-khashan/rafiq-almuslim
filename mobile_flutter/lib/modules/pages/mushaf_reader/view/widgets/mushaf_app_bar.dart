import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/gradient_app_bar.dart';
import '../../../../../core/components/mushaf_download_action.dart';
import '../../../../../core/models/download_models.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/repository/mushaf/mushaf_page_repository.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../controller/mushaf_reader_cubit.dart';
import 'bookmarks_sheet.dart';

/// Surah title, bookmark actions, full-mushaf download and its progress.
class MushafAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MushafAppBar({super.key, required this.surahs, required this.index});

  final List<FullQuranModel> surahs;
  final int index;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 3);

  /// The opened surah while [page] is one of its pages, else the surah that
  /// starts last on or before [page].
  int _surahAt(int page) {
    final own = surahs[index].pages;
    if (page >= (own.first as int) && page <= (own.last as int)) return index;
    final i = surahs.lastIndexWhere((s) => (s.pages.first as int) <= page);
    return i < 0 ? index : i;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.brightnessOf(context) == Brightness.dark;
    final cubit = MushafReaderCubit.get(context);
    final repo = sl<MushafPageRepository>();
    return GradientAppBar(
      // Across surahs (wird / juz) the title follows the page shown.
      titleWidget: BlocSelector<MushafReaderCubit, MushafReaderState, int>(
        selector: (s) => s.selectedPage,
        builder: (context, page) => Text(
          surahs[_surahAt(page)].arabicName,
          style: TextStyle(
            fontSize: 30.fontSize,
            letterSpacing: 1.2,
            color: isDark ? Colors.white : AppColors.primaryDark,
            fontFamily: AppFonts.kitab,
          ),
        ),
      ),
      leadingIconColor: isDark ? Colors.white : AppColors.primaryDark,
      titleStyle: TextStyle(
        fontSize: 30.fontSize,
        letterSpacing: 1.2,
        color: isDark ? Colors.white : AppColors.primaryDark,
        fontFamily: AppFonts.kitab,
      ),
      actions: [
        BlocSelector<MushafReaderCubit, MushafReaderState, bool>(
          selector: (s) => s.isCurrentBookmarked,
          builder: (context, marked) => IconButton(
            tooltip: marked ? 'إزالة العلامة' : 'إضافة علامة',
            onPressed: cubit.toggleBookmark,
            icon: Icon(
              marked ? PhosphorIconsFill.bookmarkSimple : PhosphorIconsRegular.bookmarkSimple,
              color: isDark ? Colors.white : AppColors.primaryDark,
            ),
          ),
        ),
        IconButton(
          tooltip: 'العلامات',
          onPressed: () => showBookmarksSheet(context, cubit, surahs),
          icon: Icon(
            PhosphorIconsRegular.bookmarks,
            color: isDark ? Colors.white : AppColors.primaryDark,
          ),
        ),

        ValueListenableBuilder<PackProgress>(
          valueListenable: repo.progress,
          builder: (context, p, _) {
            if (p.isRunning) {
              return IconButton(
                tooltip: 'إيقاف تحميل المصحف',
                onPressed: repo.cancel,
                icon: Icon(
                  PhosphorIconsRegular.stopCircle,
                  color: isDark ? Colors.white : AppColors.primaryDark,
                ),
              );
            }
            if (repo.downloadedCount() >= MushafPageRepository.pageCount) {
              return const SizedBox.shrink();
            }
            return IconButton(
              tooltip: 'تحميل المصحف كامل',
              onPressed: () => startMushafDownload(context),
              icon: Icon(
                PhosphorIconsRegular.downloadSimple,
                color: isDark ? Colors.white : AppColors.primaryDark,
              ),
            );
          },
        ),
        EndDrawerButton(color: isDark ? Colors.white : AppColors.primaryDark),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: ValueListenableBuilder<PackProgress>(
          valueListenable: repo.progress,
          builder: (context, p, _) => p.isRunning
              ? LinearProgressIndicator(
                  value: p.fraction,
                  minHeight: 3,
                  color: isDark ? AppColors.secondary : AppColors.secondaryDark,
                  backgroundColor: Colors.white24,
                )
              : const SizedBox(height: 3),
        ),
      ),
    );
  }
}
