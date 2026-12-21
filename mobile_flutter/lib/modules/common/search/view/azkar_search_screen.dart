import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/data/azkar_data.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/search/azkar_search.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/arabic_search.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import 'search_widgets.dart';

/// Search the azkar and dua categories by title, and the texts stored on
/// the device.
class AzkarSearchScreen extends StatefulWidget {
  const AzkarSearchScreen({super.key});

  @override
  State<AzkarSearchScreen> createState() => _AzkarSearchScreenState();
}

class _AzkarSearchScreenState extends State<AzkarSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  ArabicSearch _query = ArabicSearch('');
  List<AzkarSearchHit> _titles = const [];
  List<AzkarSearchHit> _texts = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final q = ArabicSearch(_controller.text);
      final r = AzkarSearch.run(q);
      if (mounted) {
        setState(() {
          _query = q;
          _titles = r.titles;
          _texts = r.texts;
        });
      }
    });
  }

  void _open(AzkarSearchHit h) => RouterHandler.navigate(
    context,
    AppRouterKeys.azkarDetails,
    extra: AzkarDetailsArgs(id: h.categoryId, title: h.categoryTitle),
  );

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.brightnessOf(context) == Brightness.dark;

    final palette = context.palette;
    final stored = AzkarSearch.storedCategories();
    final partial = stored < AzkarData.categoryCount;
    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: GradientAppBar(
        leadingIconColor: isDark ? Colors.white : AppColors.primaryDark,
        titleWidget: SearchField(
          controller: _controller,
          hint: 'ابحث في الأذكار والأدعية…',
          onChanged: _onChanged,
        ),
        centerTitle: false,
      ),
      body: _query.isEmpty
          ? SearchMessage(
              icon: PhosphorIconsRegular.listMagnifyingGlass,
              title: 'ابحث عن ذكر أو دعاء',
              subtitle: partial
                  ? 'البحث في عناوين الأبواب كلها، وفي نصوص ${convertToArabic(stored.toString())} باب محفوظ. حمّل «الأذكار والأدعية» من التنزيلات للبحث في كل النصوص.'
                  : 'البحث لا يتأثر بالتشكيل، ويشمل العناوين ونصوص الأذكار.',
            )
          : _titles.isEmpty && _texts.isEmpty
          ? const SearchMessage(
              icon: PhosphorIconsRegular.magnifyingGlassMinus,
              title: 'لا توجد نتائج',
              subtitle: 'جرّب كلمة أخرى.',
            )
          : ListView(
              padding: context.contentPadding(
                top: 12.height,
                bottom: 24.height,
              ),
              children: [
                if (_titles.isNotEmpty) ...[
                  _Header(
                    'الأبواب (${convertToArabic(_titles.length.toString())})',
                  ),
                  for (final h in _titles)
                    _ResultCard(
                      onTap: () => _open(h),
                      child: Row(
                        children: [
                          Icon(
                            PhosphorIconsFill.bookmarkSimple,
                            color: AppColors.primary,
                            size: 20.radius,
                          ),
                          SizedBox(width: 10.width),
                          Expanded(
                            child: HighlightedText(
                              h.categoryTitle,
                              query: _query,
                              style: TextStyle(
                                fontFamily: AppFonts.kitab,
                                fontSize: 16.fontSize,
                                fontWeight: FontWeight.w700,
                                color: palette.text,
                              ),
                            ),
                          ),
                          Icon(
                            PhosphorIconsRegular.caretRight,
                            size: 14.radius,
                            color: palette.textSub,
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: 8.height),
                ],
                if (_texts.isNotEmpty) ...[
                  _Header(
                    'في النصوص (${convertToArabic(_texts.length.toString())})',
                  ),
                  for (final h in _texts)
                    _ResultCard(
                      onTap: () => _open(h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.categoryTitle,
                            style: TextStyle(
                              fontFamily: AppFonts.kitab,
                              fontSize: 12.5.fontSize,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: 6.height),
                          HighlightedText(
                            _query.snippet(h.text!),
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
                ],
              ],
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 8.height, top: 4.height),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: AppFonts.head,
        fontSize: 15.fontSize,
        fontWeight: FontWeight.w700,
        color: context.palette.textSub,
      ),
    ),
  );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: context.palette.card,
      elevation: 0,
      margin: EdgeInsets.only(bottom: 8.height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.radius),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.radius),
        onTap: onTap,
        child: Padding(padding: EdgeInsets.all(14.radius), child: child),
      ),
    );
  }
}
