import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/collapsing_header.dart';
import '../../../../core/components/pack_download_button.dart';
import '../../../../core/data/surah_head_data.dart';
import '../../../../core/data/tafsir_books.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/repository/tafsir/tafsir_repository.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';
import '../../quran_index/view/widgets/surah_index_tile.dart';

/// Tafsir from the home page: pick a book (remembered), then a surah.
class TafsirIndexScreen extends StatefulWidget {
  const TafsirIndexScreen({super.key});

  @override
  State<TafsirIndexScreen> createState() => _TafsirIndexScreenState();
}

class _TafsirIndexScreenState extends State<TafsirIndexScreen> {
  late TafsirBook _book = TafsirBooks.byId(
    PreferenceUtils.getInt(StorageKey.tafsirBook),
  );

  void _select(TafsirBook b) {
    PreferenceUtils.setInt(StorageKey.tafsirBook, b.id);
    setState(() => _book = b);
  }

  @override
  Widget build(BuildContext context) {
    final surahs = SurahHeadData.surahhead;
    final padding = context.contentPadding(
      top: 14.height,
      maxWidth: kMaxContentWidth,
    );
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          CollapsingHeader(
            title: 'التفسير',
            icon: PhosphorIconsRegular.bookOpenText,
            expandedHeight: 130,
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => RouterHandler.pop(context),
              icon: const Icon(
                PhosphorIconsRegular.caretLeft,
                color: Colors.white,
              ),
            ),
          ),
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('كتاب التفسير'),
                  SizedBox(height: 8.height),
                  for (final b in TafsirBooks.all)
                    _BookOption(
                      book: b,
                      selected: b.id == _book.id,
                      onTap: () => _select(b),
                    ),
                  SizedBox(height: 10.height),
                  _Label('اختر السورة'),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: context.contentPadding(
              top: 8.height,
              bottom: 40.height,
              maxWidth: kMaxContentWidth,
            ),
            sliver: SliverList.builder(
              itemCount: surahs.length,
              itemBuilder: (context, i) => SurahIndexTile(
                index: i,
                surah: surahs[i],
                onTap: () => RouterHandler.navigate(
                  context,
                  AppRouterKeys.tafsirReader,
                  extra: TafsirReaderArgs(
                    surahNumber: i + 1,
                    surahName: surahs[i].nameAr,
                    bookId: _book.id,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: AppFonts.kitab,
      fontSize: 17.fontSize,
      fontWeight: FontWeight.w700,
      color: context.palette.text,
    ),
  );
}

/// A tafsir book as a selectable row: name, author, and a check when chosen.
class _BookOption extends StatelessWidget {
  const _BookOption({
    required this.book,
    required this.selected,
    required this.onTap,
  });

  final TafsirBook book;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final repo = sl<TafsirRepository>();
    final radius = BorderRadius.circular(16.radius);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.height),
      child: Material(
        color: selected ? palette.primaryBg : palette.card,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: 56.radius),
            padding: EdgeInsets.symmetric(
              horizontal: 14.width,
              vertical: 10.height,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.1),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? PhosphorIconsFill.radioButton
                      : PhosphorIconsRegular.circle,
                  color: selected ? AppColors.primary : palette.textSub,
                ),
                SizedBox(width: 12.width),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.name,
                        style: TextStyle(
                          fontFamily: AppFonts.kitab,
                          fontSize: 16.fontSize,
                          fontWeight: FontWeight.w700,
                          color: palette.text,
                        ),
                      ),
                      Text(
                        book.author,
                        style: TextStyle(
                          fontFamily: AppFonts.kitab,
                          fontSize: 13.fontSize,
                          color: palette.textSub,
                        ),
                      ),
                      Text(
                        'التحميل الكامل: ${book.sizeLabel}',
                        style: TextStyle(
                          fontFamily: AppFonts.kitab,
                          fontSize: 12.fontSize,
                          color: palette.textSub,
                        ),
                      ),
                    ],
                  ),
                ),
                PackDownloadButton(
                  progress: repo.progressFor(book.id),
                  onDownload: () => repo.downloadBook(book.id),
                  onCancel: () => repo.cancel(book.id),
                  downloadTooltip: 'تحميل ${book.name} للقراءة بدون إنترنت',
                  startedMessage: 'بدأ تحميل ${book.name}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
