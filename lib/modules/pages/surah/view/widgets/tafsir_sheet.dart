import 'package:flutter/material.dart';

import '../../../../../core/components/error_retry_view.dart';
import '../../../../../core/components/favorite_button.dart';
import '../../../../../core/services/favorites/favorites.dart';
import '../../../../../core/data/tafsir_books.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/repository/tafsir/tafsir_repository.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/constant/storage_key.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../../../../core/utils/functions/shared_preferance_utils.dart';
import '../../../tafsir/view/widgets/tafsir_text_view.dart';
import '../../../../../core/utils/functions/surah_title.dart';

/// The tafsir of one ayah, with a choice of book (remembered).
Future<void> showTafsirSheet(
  BuildContext context, {
  required int surah,
  required int ayah,
  required String ayahText,
  String surahName = '',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.radius)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) => _TafsirSheet(
        surah: surah,
        ayah: ayah,
        ayahText: ayahText,
        surahName: surahName,
        controller: controller,
      ),
    ),
  );
}

class _TafsirSheet extends StatefulWidget {
  const _TafsirSheet({
    required this.surah,
    required this.ayah,
    required this.ayahText,
    required this.surahName,
    required this.controller,
  });

  final int surah;
  final int ayah;
  final String ayahText;
  final String surahName;
  final ScrollController controller;

  @override
  State<_TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<_TafsirSheet> {
  final _repo = sl<TafsirRepository>();
  late TafsirBook _book = TafsirBooks.byId(
    PreferenceUtils.getInt(StorageKey.tafsirBook),
  );
  late Future<String> _text = _load();

  Future<String> _load() => _repo.ayah(_book.id, widget.surah, widget.ayah)
    ..then((t) => _loaded = t, onError: (_) {});

  String _loaded = '';

  Favorite _favorite() => Favorite(
    kind: FavoriteKind.tafsir,
    key: '${_book.id}:${widget.surah}:${widget.ayah}',
    title: [
      _book.name,
      if (widget.surahName.isNotEmpty) surahTitle(widget.surahName),
      'آية ${convertToArabic('${widget.ayah}')}',
    ].join(' - '),
    text: '${widget.ayahText}\n\n$_loaded',
    surah: widget.surah,
    ayah: widget.ayah,
    bookId: _book.id,
  );

  void _select(TafsirBook b) {
    if (b.id == _book.id) return;
    PreferenceUtils.setInt(StorageKey.tafsirBook, b.id);
    setState(() {
      _book = b;
      _text = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final body = TextStyle(
      fontFamily: AppFonts.kitab,
      fontSize: 19.fontSize,
      height: 1.9,
      color: palette.text,
    );
    return ListView(
      controller: widget.controller,
      padding: EdgeInsets.fromLTRB(20.width, 12.height, 20.width, 28.height),
      children: [
        Center(
          child: Container(
            width: 44.width,
            height: 4.height,
            decoration: BoxDecoration(
              color: palette.divider,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        SizedBox(height: 14.height),
        Text(
          '${widget.ayahText} ﴿${convertToArabic('${widget.ayah}')}﴾',
          textAlign: TextAlign.center,
          style: body.copyWith(
            fontSize: 21.fontSize,
            color: palette.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 14.height),
        SizedBox(
          height: 42.radius,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: TafsirBooks.all.length,
            separatorBuilder: (_, _) => SizedBox(width: 8.width),
            itemBuilder: (context, i) {
              final b = TafsirBooks.all[i];
              final selected = b.id == _book.id;
              return ChoiceChip(
                label: Text(b.name),
                selected: selected,
                onSelected: (_) => _select(b),
                showCheckmark: false,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  fontFamily: AppFonts.kitab,
                  color: selected ? Colors.white : palette.text,
                ),
              );
            },
          ),
        ),
        SizedBox(height: 6.height),
        Row(
          children: [
            Expanded(
              child: Text(
                _book.author,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 13.fontSize,
                  color: palette.textSub,
                ),
              ),
            ),
            FavoriteButton(
              key: ValueKey(_book.id),
              favorite: _favorite,
              color: palette.primary,
            ),
          ],
        ),
        Divider(height: 24.height, color: palette.divider),
        FutureBuilder<String>(
          future: _text,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 40.height),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }
            if (snap.hasError) {
              return ErrorRetryView(
                message: 'تعذّر تحميل التفسير، تأكد من الاتصال بالإنترنت',
                onRetry: () => setState(() => _text = _load()),
              );
            }
            return Padding(
              padding: EdgeInsets.only(top: 4.height),
              child: TafsirTextView(html: snap.data ?? '', style: body),
            );
          },
        ),
      ],
    );
  }
}
