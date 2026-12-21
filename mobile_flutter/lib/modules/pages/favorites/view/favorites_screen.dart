import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/services.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/share/share_sheet.dart';
import '../../../../core/data/surah_head_data.dart';
import '../../../../core/data/tafsir_books.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/favorites/favorites.dart';
import '../../../../core/services/share/share_content.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';

/// Saved ayahs, surahs, hadiths, azkar and tafsirs, newest first, with a
/// filter by kind. Each shows its text; ayahs, surahs and tafsirs open too.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  /// null = all kinds.
  FavoriteKind? _kind;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final fg = dark ? Colors.white : AppColors.primaryDark;
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: 'المفضلة',
        leadingIconColor: fg,
        titleStyle: TextStyle(
          color: fg,
          fontWeight: FontWeight.w500,
          fontSize: 23.fontSize,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: Favorites.revision,
        builder: (context, _, _) {
          final all = Favorites.all;
          if (all.isEmpty) return const _Empty();
          final kinds = [
            for (final k in FavoriteKind.values)
              if (all.any((f) => f.kind == k)) k,
          ];
          final kind = kinds.contains(_kind) ? _kind : null;
          final list = kind == null
              ? all
              : all.where((f) => f.kind == kind).toList();
          return Column(
            children: [
              SizedBox(
                height: 54.height,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.width,
                    vertical: 8.height,
                  ),
                  children: [
                    _Filter(
                      label: 'الكل (${convertToArabic('${all.length}')})',
                      selected: kind == null,
                      onTap: () => setState(() => _kind = null),
                    ),
                    for (final k in kinds)
                      _Filter(
                        label:
                            '${k.label} (${convertToArabic('${all.where((f) => f.kind == k).length}')})',
                        selected: kind == k,
                        onTap: () => setState(() => _kind = k),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: context.contentPadding(
                    top: 4.height,
                    bottom: 32.height,
                    maxWidth: kMaxContentWidth,
                  ),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.height),
                  itemBuilder: (context, i) =>
                      _FavoriteCard(key: ValueKey(list[i].id), item: list[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.width),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          fontFamily: AppFonts.kitab,
          color: selected ? Colors.white : context.palette.text,
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.radius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              PhosphorIconsRegular.heart,
              size: 64.radius,
              color: AppColors.secondary,
            ),
            SizedBox(height: 16.height),
            Text(
              'لا يوجد شيء في المفضلة بعد',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 20.fontSize,
                fontWeight: FontWeight.w700,
                color: palette.text,
              ),
            ),
            SizedBox(height: 8.height),
            Text(
              'اضغط على ♡ بجانب أي آية أو سورة أو حديث أو ذكر أو تفسير '
              'لتحفظه هنا وتعود إليه بسهولة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 15.fontSize,
                height: 1.7,
                color: palette.textSub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatefulWidget {
  const _FavoriteCard({super.key, required this.item});

  final Favorite item;

  @override
  State<_FavoriteCard> createState() => _FavoriteCardState();
}

class _FavoriteCardState extends State<_FavoriteCard> {
  bool _expanded = false;

  Favorite get f => widget.item;

  bool get _opens =>
      f.surah > 0 &&
      (f.kind == FavoriteKind.ayah ||
          f.kind == FavoriteKind.surah ||
          f.kind == FavoriteKind.tafsir);

  void _open() {
    final index = f.surah - 1;
    if (index < 0 || index >= SurahHeadData.surahhead.length) return;
    if (f.kind == FavoriteKind.tafsir) {
      RouterHandler.navigate(
        context,
        AppRouterKeys.tafsirReader,
        extra: TafsirReaderArgs(
          surahNumber: f.surah,
          surahName: SurahHeadData.surahhead[index].nameAr,
          bookId: TafsirBooks.byId(f.bookId).id,
          initialAyah: f.ayah,
        ),
      );
      return;
    }
    RouterHandler.navigate(
      context,
      AppRouterKeys.surah,
      extra: SurahArgs(
        surahs: SurahHeadData.surahhead,
        index: index,
        initialAyah: f.ayah > 0 ? f.ayah : 1,
      ),
    );
  }

  ShareContent get _share => ShareContent(
    kind: switch (f.kind) {
      FavoriteKind.ayah || FavoriteKind.surah => ShareKind.ayah,
      FavoriteKind.hadith => ShareKind.hadith,
      FavoriteKind.zikr => ShareKind.zikr,
      FavoriteKind.tafsir => ShareKind.tafsir,
    },
    text: f.text.trim(),
    source: f.title,
  );

  Future<void> _remove() async {
    await Favorites.remove(f);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: const Text('أُزيلت من المفضلة'),
          action: SnackBarAction(
            label: 'تراجع',
            onPressed: () => Favorites.toggle(f),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(18.radius);
    final textStyle = TextStyle(
      fontFamily: AppFonts.kitab,
      fontSize: 18.fontSize,
      height: 1.8,
      color: palette.text,
    );
    return Material(
      color: palette.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: _opens ? _open : _toggle,
        child: Container(
          padding: EdgeInsets.fromLTRB(16.width, 12.height, 8.width, 6.height),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.width,
                      vertical: 2.height,
                    ),
                    decoration: BoxDecoration(
                      color: palette.primaryBg,
                      borderRadius: BorderRadius.circular(8.radius),
                    ),
                    child: Text(
                      _kindLabel(f.kind),
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontSize: 12.fontSize,
                        color: palette.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.width),
                  Expanded(
                    child: Text(
                      f.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontSize: 15.fontSize,
                        fontWeight: FontWeight.w700,
                        color: palette.text,
                      ),
                    ),
                  ),
                ],
              ),
              if (f.text.trim().isNotEmpty) ...[
                SizedBox(height: 8.height),
                Padding(
                  padding: EdgeInsetsDirectional.only(end: 8.width),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      // "Read more" only when the text is cut.
                      final painter = TextPainter(
                        text: TextSpan(text: f.text.trim(), style: textStyle),
                        textDirection: Directionality.of(context),
                        textScaler: MediaQuery.textScalerOf(context),
                        maxLines: _maxLines,
                      )..layout(maxWidth: box.maxWidth);
                      final cut = painter.didExceedMaxLines;
                      painter.dispose();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            f.text.trim(),
                            maxLines: _expanded ? null : _maxLines,
                            overflow: _expanded ? null : TextOverflow.ellipsis,
                            style: textStyle,
                          ),
                          if (cut || _expanded)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton(
                                onPressed: _toggle,
                                child: Text(
                                  _expanded ? 'عرض أقل' : 'اقرأ المزيد',
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
              Row(
                children: [
                  const Spacer(),
                  if (_opens)
                    IconButton(
                      tooltip: 'افتح',
                      onPressed: _open,
                      icon: Icon(
                        PhosphorIconsRegular.arrowSquareOut,
                        color: palette.primary,
                      ),
                    ),
                  IconButton(
                    tooltip: 'نسخ',
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: '${f.text.trim()}\n\n${f.title}'),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text('تم النسخ'),
                        ),
                      );
                    },
                    icon: Icon(PhosphorIconsRegular.copy, color: palette.primary),
                  ),
                  IconButton(
                    tooltip: 'مشاركة',
                    onPressed: () => showShareSheet(context, _share),
                    icon: Icon(PhosphorIconsRegular.shareNetwork, color: palette.primary),
                  ),
                  IconButton(
                    tooltip: 'إزالة من المفضلة',
                    onPressed: _remove,
                    icon: const Icon(
                      PhosphorIconsFill.heart,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _maxLines = 6;

  void _toggle() => setState(() => _expanded = !_expanded);

  static String _kindLabel(FavoriteKind k) => switch (k) {
    FavoriteKind.ayah => 'آية',
    FavoriteKind.surah => 'سورة',
    FavoriteKind.hadith => 'حديث',
    FavoriteKind.zikr => 'ذكر',
    FavoriteKind.tafsir => 'تفسير',
  };
}
