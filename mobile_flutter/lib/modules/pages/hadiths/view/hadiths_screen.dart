import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/components/collapsing_header.dart';
import '../../../../core/data/hadith_data.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_layout.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../common/search/view/hadith_search_screen.dart';
import '../../../common/search/view/search_widgets.dart';
import 'widgets/hadith_book_tile.dart';

/// Hadith books: a list on phones, a two-column grid on wide screens.
class HadithsScreen extends StatelessWidget {
  const HadithsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final books = HadithData.hadith;
    final wide = context.isLargeScreen || context.isLandscape;
    Widget tile(BuildContext context, int index) =>
        HadithBookTile(index: index, book: books[index]);
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const CollapsingHeader(
            title: 'الأحاديث',
            icon: PhosphorIconsFill.books,
          ),
          SliverPadding(
            padding: context.contentPadding(
              top: 14.height,
              maxWidth: wide ? 1000 : kMaxContentWidth,
            ),
            sliver: SliverToBoxAdapter(
              child: SearchEntryCard(
                hint: 'ابحث في الأحاديث…',
                screen: (_) => const HadithSearchScreen(),
              ),
            ),
          ),
          SliverPadding(
            padding: context.contentPadding(
              bottom: AppLayout.navBarBottomPadding(context),
              maxWidth: wide ? 1000 : kMaxContentWidth,
            ),
            sliver: wide
                ? SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      tile,
                      childCount: books.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10.width,
                      mainAxisExtent: 104.height * context.textFactor,
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      tile,
                      childCount: books.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
