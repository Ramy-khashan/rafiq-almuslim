import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../core/components/error_retry_view.dart';
import '../../../../core/components/favorite_button.dart';
import '../../../../core/models/mushaf_layout.dart';
import '../../../../core/services/favorites/favorites.dart';
import '../../../../core/services/reading/reading_positions.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/data/tafsir_books.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/repository/tafsir/tafsir_repository.dart';
import '../../../../core/services/data_init/data_init_service.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';
import 'widgets/tafsir_text_view.dart';
import '../../../../core/utils/functions/surah_title.dart';

/// One surah, each ayah followed by its tafsir from the chosen book. The
/// book can be switched from the app bar; each ayah's tafsir loads as it
/// scrolls into view (cached, or offline once the book is downloaded).
///
/// The list is anchored by item (ScrollablePositionedList), so a tafsir
/// that finishes loading above the screen never pushes the text being read.
/// Loaded texts are kept for the screen's life, and the next few ayahs are
/// fetched ahead. Opens where reading stopped and shows the current ayah.
class TafsirReaderScreen extends StatefulWidget {
  const TafsirReaderScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.bookId,
    this.initialAyah,
  });

  final int surahNumber;
  final String surahName;
  final int bookId;

  /// 1-based; null continues where reading stopped.
  final int? initialAyah;

  @override
  State<TafsirReaderScreen> createState() => _TafsirReaderScreenState();
}

class _TafsirReaderScreenState extends State<TafsirReaderScreen> {
  late TafsirBook _book = TafsirBooks.byId(widget.bookId);
  late Future<List<QuranModel>> _ayahs = _loadAyahs();
  late final int _startAyah =
      widget.initialAyah ??
      ReadingPositions.ayahIn(ReadingMode.tafsir, widget.surahNumber);

  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  final ValueNotifier<int> _visible = ValueNotifier(1);
  List<int> _pages = const [];
  Timer? _saveTimer;

  /// Tafsir texts loaded so far, by "book:ayah".
  final Map<String, Future<String>> _texts = {};

  Future<List<QuranModel>> _loadAyahs() async {
    final ayahs = await DataInitService.instance.getQuranSurah(
      widget.surahNumber,
    );
    try {
      _pages = await MushafLayoutRepository.pagesOfSurah(widget.surahNumber);
    } catch (_) {}
    return ayahs;
  }

  @override
  void initState() {
    super.initState();
    _visible.value = _startAyah;
    _positions.itemPositions.addListener(_onScroll);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onScroll);
    _saveTimer?.cancel();
    _save();
    _visible.dispose();
    super.dispose();
  }

  int _pageOf(int ayah) =>
      ayah >= 1 && ayah <= _pages.length ? _pages[ayah - 1] : 0;

  Future<String> tafsirOf(int ayah) {
    for (var a = ayah + 1; a <= ayah + 3; a++) {
      _fetch(a); // ahead of the scroll
    }
    return _fetch(ayah);
  }

  /// Texts already loaded, for building a card without a loading frame.
  final Map<String, String> _done = {};

  String? loadedOf(int ayah) => _done['${_book.id}:$ayah'];

  Future<String> _fetch(int ayah) {
    final key = '${_book.id}:$ayah';
    return _texts.putIfAbsent(key, () {
      final f = sl<TafsirRepository>().ayah(
        _book.id,
        widget.surahNumber,
        ayah,
      );
      f.then((t) => _done[key] = t, onError: (_) => _texts.remove(key));
      return f;
    });
  }

  void _retry(int ayah) => _texts.remove('${_book.id}:$ayah');

  void _onScroll() {
    final visible = _positions.itemPositions.value.where(
      (p) => p.index > 0 && p.itemTrailingEdge > 0.08,
    );
    if (visible.isEmpty) return;
    final top = visible.reduce((a, b) => a.index < b.index ? a : b).index;
    if (top == _visible.value) return;
    _visible.value = top;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), _save);
  }

  void _save() => ReadingPositions.save(
    ReadingMode.tafsir,
    ReadingSpot(
      surah: widget.surahNumber,
      ayah: _visible.value,
      page: _pageOf(_visible.value),
      bookId: _book.id,
    ),
  );

  void _select(TafsirBook b) {
    PreferenceUtils.setInt(StorageKey.tafsirBook, b.id);
    setState(() => _book = b);
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final fg = dark ? Colors.white : AppColors.primaryDark;
    String n(int v) => convertToArabic('$v');
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: widget.surahName,
        leadingIconColor: fg,
        titleStyle: TextStyle(
          color: fg,
          fontWeight: FontWeight.w500,
          fontSize: 23.fontSize,
          fontFamily: AppFonts.kitab,
        ),
        actions: [
          PopupMenuButton<TafsirBook>(
            tooltip: 'كتاب التفسير',
            icon: Icon(PhosphorIconsFill.bookOpenText, color: fg),
            onSelected: _select,
            itemBuilder: (_) => [
              for (final b in TafsirBooks.all)
                CheckedPopupMenuItem(
                  value: b,
                  checked: b.id == _book.id,
                  child: Text(
                    b.name,
                    style: const TextStyle(fontFamily: AppFonts.kitab),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<QuranModel>>(
        future: _ayahs,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          final ayahs = snap.data ?? const [];
          if (snap.hasError || ayahs.isEmpty) {
            return ErrorRetryView(
              message: 'تعذّر تحميل السورة، تأكد من الاتصال بالإنترنت',
              onRetry: () => setState(() => _ayahs = _loadAyahs()),
            );
          }
          return Stack(
            children: [
              ScrollablePositionedList.builder(
                itemScrollController: _scroll,
                itemPositionsListener: _positions,
                initialScrollIndex: _startAyah > 1
                    ? _startAyah.clamp(1, ayahs.length)
                    : 0,
                padding: context
                    .contentPadding(
                      top: 0,
                      bottom: 72.height,
                      maxWidth: kMaxContentWidth,
                    )
                    .resolve(Directionality.of(context)),
                // The book line + one card per ayah.
                itemCount: ayahs.length + 1,
                itemBuilder: (context, i) => i == 0
                    ? _BookBanner(book: _book)
                    : _AyahTafsirCard(
                        key: ValueKey('${_book.id}-$i'),
                        book: _book,
                        surah: widget.surahNumber,
                        surahName: widget.surahName,
                        ayah: i,
                        text: ayahs[i - 1].textAr,
                        tafsir: tafsirOf,
                        loaded: loadedOf,
                        onRetry: _retry,
                      ),
              ),
              // Where the reader is.
              PositionedDirectional(
                bottom: 16.height,
                start: 0,
                end: 0,
                child: Center(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _visible,
                    builder: (context, ayah, _) {
                      final page = _pageOf(ayah);
                      return Material(
                        color: AppColors.primary,
                        elevation: 3,
                        borderRadius: BorderRadius.circular(20.radius),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.width,
                            vertical: 6.height,
                          ),
                          child: Text(
                            'آية ${n(ayah)} من ${n(ayahs.length)}'
                            '${page > 0 ? ' • صفحة ${n(page)}' : ''}',
                            style: TextStyle(
                              fontFamily: AppFonts.kitab,
                              fontSize: 14.fontSize,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BookBanner extends StatelessWidget {
  const _BookBanner({required this.book});
  final TafsirBook book;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.height),
      child: Column(
        children: [
          Text(
            book.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 18.fontSize,
              fontWeight: FontWeight.w700,
              color: palette.primary,
            ),
          ),
          Text(
            book.author,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 13.fontSize,
              color: palette.textSub,
            ),
          ),
        ],
      ),
    );
  }
}

class _AyahTafsirCard extends StatefulWidget {
  const _AyahTafsirCard({
    super.key,
    required this.book,
    required this.surah,
    required this.surahName,
    required this.ayah,
    required this.text,
    required this.tafsir,
    required this.loaded,
    required this.onRetry,
  });

  final TafsirBook book;
  final int surah;
  final String surahName;
  final int ayah;
  final String text;

  /// The ayah's tafsir, cached by the screen.
  final Future<String> Function(int ayah) tafsir;
  final void Function(int ayah) onRetry;

  /// The tafsir if already loaded.
  final String? Function(int ayah) loaded;

  @override
  State<_AyahTafsirCard> createState() => _AyahTafsirCardState();
}

class _AyahTafsirCardState extends State<_AyahTafsirCard> {
  late Future<String> _tafsir = widget.tafsir(widget.ayah);

  /// The text once loaded, shown at once when the card is rebuilt.
  late String? _loaded = widget.loaded(widget.ayah);

  @override
  void initState() {
    super.initState();
    _tafsir.then((t) {
      if (mounted) _loaded = t;
    }, onError: (_) {});
  }

  Favorite _favorite() => Favorite(
    kind: FavoriteKind.tafsir,
    key: '${widget.book.id}:${widget.surah}:${widget.ayah}',
    title:
        '${widget.book.name} - ${surahTitle(widget.surahName)} آية ${convertToArabic('${widget.ayah}')}',
    text: '${widget.text}\n\n${_loaded ?? ''}',
    surah: widget.surah,
    ayah: widget.ayah,
    bookId: widget.book.id,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final body = TextStyle(
      fontFamily: AppFonts.kitab,
      fontSize: 17.fontSize,
      height: 1.85,
      color: palette.text,
    );
    return Container(
      margin: EdgeInsets.only(bottom: 12.height),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.radius),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              16.width,
              14.height,
              16.width,
              12.height,
            ),
            decoration: BoxDecoration(
              color: palette.primaryBg,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(18.radius),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FavoriteButton(
                    favorite: _favorite,
                    color: palette.primary,
                  ),
                ),
                Text(
                  '${widget.text} ﴿${convertToArabic('${widget.ayah}')}﴾',
                  textAlign: TextAlign.center,
                  style: body.copyWith(
                    fontSize: 21.fontSize,
                    height: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16.width,
              12.height,
              16.width,
              14.height,
            ),
            child: FutureBuilder<String>(
              future: _tafsir,
              initialData: _loaded,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done &&
                    !snap.hasData) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.height),
                    child: const Center(
                      child: SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  );
                }
                if (snap.hasError) {
                  return TextButton.icon(
                    onPressed: () {
                      widget.onRetry(widget.ayah);
                      setState(() => _tafsir = widget.tafsir(widget.ayah));
                    },
                    icon: const Icon(PhosphorIconsRegular.arrowClockwise),
                    label: const Text('تعذّر التحميل، اضغط للمحاولة مرة أخرى'),
                  );
                }
                return TafsirTextView(
                  html: snap.data ?? '',
                  style: body,
                  emptyText: 'تُفسَّر هذه الآية مع الآيات المجاورة لها',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
