import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/data/surah_head_data.dart';
import '../../../../../core/data/tafsir_books.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/services/reading/reading_positions.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../mixins/last_read_mixin.dart';
import 'section_title.dart';
import '../../../../../core/utils/functions/surah_title.dart';

String _n(int v) => convertToArabic('$v');

String _surahName(int surah) =>
    surah >= 1 && surah <= SurahHeadData.surahhead.length
    ? SurahHeadData.surahhead[surah - 1].nameAr
    : '';

/// "Where you stopped": the mushaf page, the ayah in تعلّم القرآن and in
/// the tafsir, each reopening there. Hidden until something was read.
class ContinueReadingCard extends StatefulWidget {
  const ContinueReadingCard({super.key});

  @override
  State<ContinueReadingCard> createState() => _ContinueReadingCardState();
}

class _ContinueReadingCardState extends State<ContinueReadingCard>
    with LastReadMixin {
  late final Future<List<FullQuranModel>> _surahs =
      FullQuranModelLoader.loadAll();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ReadingPositions.revision,
      builder: (context, _, _) {
        final page = lastReadPage;
        final learn = ReadingPositions.last(ReadingMode.learn);
        final tafsir = ReadingPositions.last(ReadingMode.tafsir);
        if (page <= 0 && learn == null && tafsir == null) {
          return const SizedBox.shrink();
        }
        final palette = context.palette;
        final radius = BorderRadius.circular(16.radius);
        return Padding(
          padding: context.contentPadding(
            top: 12.height,
            maxWidth: kHomeMaxWidth,
          ),
          child: Material(
            color: palette.card,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16.width,
                    12.height,
                    16.width,
                    2.height,
                  ),
                  child: Text(
                    'تابع من حيث توقفت',
                    style: AppTextStyles.titleLarge(
                      context,
                      color: palette.text,
                    ),
                  ),
                ),
                if (page > 0)
                  FutureBuilder<List<FullQuranModel>>(
                    future: _surahs,
                    builder: (context, snap) {
                      final list = snap.data;
                      final surah = list == null
                          ? ''
                          : list[MushafReaderArgs.atPage(list, page).index]
                                .arabicName;
                      return _Row(
                        icon: PhosphorIconsFill.books,
                        label: 'المصحف',
                        detail: [
                          if (surah.isNotEmpty) surahTitle(surah),
                          'صفحة ${_n(page)}',
                          'الجزء ${_n(Mushaf.juzOfPage(page))}',
                        ].join(' • '),
                        onTap: openLastRead,
                      );
                    },
                  ),
                if (learn != null)
                  _Row(
                    icon: PhosphorIconsFill.bookOpenText,
                    label: ReadingMode.learn.label,
                    detail: [
                      surahTitle(_surahName(learn.surah)),
                      'آية ${_n(learn.ayah)}',
                      if (learn.page > 0) 'صفحة ${_n(learn.page)}',
                    ].join(' • '),
                    onTap: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.surah,
                      extra: SurahArgs(
                        surahs: SurahHeadData.surahhead,
                        index: learn.surah - 1,
                        initialAyah: learn.ayah,
                      ),
                    ),
                  ),
                if (tafsir != null)
                  _Row(
                    icon: PhosphorIconsFill.bookOpen,
                    label: ReadingMode.tafsir.label,
                    detail: [
                      TafsirBooks.byId(tafsir.bookId).name,
                      surahTitle(_surahName(tafsir.surah)),
                      'آية ${_n(tafsir.ayah)}',
                    ].join(' • '),
                    onTap: () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.tafsirReader,
                      extra: TafsirReaderArgs(
                        surahNumber: tafsir.surah,
                        surahName: _surahName(tafsir.surah),
                        bookId: TafsirBooks.byId(tafsir.bookId).id,
                        initialAyah: tafsir.ayah,
                      ),
                    ),
                  ),
                SizedBox(height: 6.height),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.width, vertical: 8.height),
        child: Row(
          children: [
            Container(
              width: 38.radius,
              height: 38.radius,
              decoration: BoxDecoration(
                color: palette.primaryBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20.radius),
            ),
            SizedBox(width: 12.width),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.bodySmall(
                      context,
                      color: palette.textSub,
                    ),
                  ),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium(
                      context,
                      color: palette.text,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              PhosphorIconsRegular.caretRight,
              size: 16.radius,
              color: palette.textSub,
            ),
          ],
        ),
      ),
    );
  }
}
