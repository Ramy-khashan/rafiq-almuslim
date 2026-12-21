import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/share/share_sheet.dart';
import '../../../../core/data/hadith_data.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/repository/hadith_cache/hadith_cache_repository.dart';
import '../../../../core/services/share/share_content.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/arabic_search.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/service_locator.dart';
import 'search_widgets.dart';

/// Search the hadith books stored on the device: whole downloaded books and
/// the pages already read of the others.
class HadithSearchScreen extends StatefulWidget {
  const HadithSearchScreen({super.key});

  @override
  State<HadithSearchScreen> createState() => _HadithSearchScreenState();
}

class _HadithSearchScreenState extends State<HadithSearchScreen> {
  final HadithCacheRepository _repo = sl<HadithCacheRepository>();
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  int _run = 0;

  /// null = every book.
  String? _book;
  ArabicSearch _query = ArabicSearch('');
  List<HadithSearchHit> _hits = const [];
  bool _searching = false;
  Map<String, int> _pages = const {};

  @override
  void initState() {
    super.initState();
    _loadCoverage();
  }

  Future<void> _loadCoverage() async {
    final pages = <String, int>{};
    for (final b in HadithData.hadith) {
      pages[b.slug] = await _repo.cachedPages(b.slug);
    }
    if (mounted) setState(() => _pages = pages);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _search);
  }

  Future<void> _search() async {
    final run = ++_run;
    final query = ArabicSearch(_controller.text);
    setState(() {
      _query = query;
      _hits = const [];
      _searching = !query.isEmpty;
    });
    if (query.isEmpty) return;
    final slugs = _book == null
        ? HadithData.hadith.map((b) => b.slug).toList()
        : [_book!];
    await for (final hits in _repo.search(
      query,
      slugs: slugs,
      cancelled: () => run != _run || !mounted,
    )) {
      if (run != _run || !mounted) return;
      setState(() => _hits = hits);
    }
    if (run == _run && mounted) setState(() => _searching = false);
  }

  String _bookName(String slug) =>
      HadithData.hadith.firstWhere((b) => b.slug == slug).name;

  void _open(HadithSearchHit h) {
    final palette = context.palette;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.radius)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: EdgeInsets.all(20.radius),
          children: [
            Text(
              h.number == null
                  ? _bookName(h.slug)
                  : '${_bookName(h.slug)} · حديث رقم ${convertToArabic(h.number.toString())}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 15.fontSize,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 14.height),
            HighlightedText(
              h.text,
              query: _query,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 19.fontSize,
                height: 1.9,
                color: palette.text,
              ),
            ),
            SizedBox(height: 16.height),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: h.text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم نسخ الحديث'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(PhosphorIconsRegular.copy),
                  label: const Text('نسخ'),
                ),
                SizedBox(width: 12.width),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  onPressed: () => showShareSheet(
                    context,
                    ShareContent.hadith(
                      text: h.text,
                      bookName: _bookName(h.slug),
                      number: h.number,
                    ),
                  ),
                  icon: const Icon(PhosphorIconsRegular.shareNetwork),
                  label: const Text('مشاركة'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.brightnessOf(context) == Brightness.dark;

    final palette = context.palette;
    final scope = _book == null
        ? HadithData.hadith.map((b) => b.slug)
        : [_book!];
    final noData =
        _pages.isNotEmpty && scope.every((s) => (_pages[s] ?? 0) == 0);
    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: GradientAppBar(
        leadingIconColor: isDark ? Colors.white : AppColors.primaryDark,

        titleWidget: SearchField(
          controller: _controller,
          hint: 'ابحث في الأحاديث…',
          onChanged: _onChanged,
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52.height,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: 12.width,
                vertical: 8.height,
              ),
              children: [
                _chip('كل الكتب', null),
                for (final b in HadithData.hadith) _chip(b.name, b.slug),
              ],
            ),
          ),
          Expanded(child: _body(noData)),
        ],
      ),
    );
  }

  Widget _chip(String label, String? slug) {
    final selected = _book == slug;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.width),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.kitab,
            color: selected ? Colors.white : context.palette.text,
          ),
        ),
        selected: selected,
        selectedColor: AppColors.primary,
        showCheckmark: false,
        onSelected: (_) {
          setState(() => _book = slug);
          _search();
        },
      ),
    );
  }

  Widget _body(bool noData) {
    final palette = context.palette;
    if (noData) {
      return const SearchMessage(
        icon: PhosphorIconsRegular.cloudArrowDown,
        title: 'لا توجد أحاديث محفوظة للبحث فيها',
        subtitle:
            'حمّل كتب الحديث من «التنزيلات» للبحث فيها كاملة، أو اقرأ صفحات منها أولًا.',
      );
    }
    if (_query.isEmpty) {
      return const SearchMessage(
        icon: PhosphorIconsRegular.listMagnifyingGlass,
        title: 'ابحث بكلمة أو أكثر',
        subtitle:
            'البحث لا يتأثر بالتشكيل. يشمل الكتب المحمّلة كاملة والصفحات التي قرأتها من غيرها.',
      );
    }
    if (_hits.isEmpty) {
      return _searching
          ? const Center(child: CircularProgressIndicator())
          : const SearchMessage(
              icon: PhosphorIconsRegular.magnifyingGlassMinus,
              title: 'لا توجد نتائج',
              subtitle: 'جرّب كلمة أخرى أو حمّل باقي الكتب من التنزيلات.',
            );
    }
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16.width,
            vertical: 4.height,
          ),
          child: Row(
            children: [
              Text(
                '${convertToArabic(_hits.length.toString())} نتيجة',
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 13.fontSize,
                  color: palette.textSub,
                ),
              ),
              if (_searching) ...[
                SizedBox(width: 8.width),
                SizedBox.square(
                  dimension: 14.radius,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: context.contentPadding(bottom: 24.height),
            itemCount: _hits.length,
            itemBuilder: (context, i) {
              final h = _hits[i];
              return Card(
                color: palette.card,
                elevation: 0,
                margin: EdgeInsets.only(bottom: 8.height),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.radius),
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.1),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.radius),
                  onTap: () => _open(h),
                  child: Padding(
                    padding: EdgeInsets.all(14.radius),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h.number == null
                              ? _bookName(h.slug)
                              : '${_bookName(h.slug)} · ${convertToArabic(h.number.toString())}',
                          style: TextStyle(
                            fontFamily: AppFonts.kitab,
                            fontSize: 12.5.fontSize,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(height: 6.height),
                        HighlightedText(
                          _query.snippet(h.text),
                          query: _query,
                          maxLines: 4,
                          style: TextStyle(
                            fontFamily: AppFonts.kitab,
                            fontSize: 15.fontSize,
                            height: 1.7,
                            color: palette.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
