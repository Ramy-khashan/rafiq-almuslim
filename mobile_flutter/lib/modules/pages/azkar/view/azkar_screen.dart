import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/components/collapsing_header.dart';
import '../../../../core/data/azkar_data.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_layout.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../common/search/view/azkar_search_screen.dart';
import '../../../common/search/view/search_widgets.dart';
import 'widgets/azkar_tile.dart';

/// Azkar categories: a list on phones, a two-column grid on wide screens.
class AzkarScreen extends StatelessWidget {
  const AzkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = AzkarData.azkarData;
    final wide = context.isLargeScreen || context.isLandscape;
    final padding = context.contentPadding(
      top: 0,
      bottom: AppLayout.navBarBottomPadding(context),
      maxWidth: (wide ? 1000.width : kMaxContentWidth),
    );
    Widget tile(BuildContext context, int index) => AzkarTile(
      index: index,
      id: items[index].id,
      title: items[index].title,
      maxLines: wide ? 2 : null,
    );
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const CollapsingHeader(
            title: 'الأذكار',
            icon: PhosphorIconsRegular.bookOpen,
          ),
          SliverPadding(
            padding: context.contentPadding(
              top: 14.height,
              maxWidth: (wide ? 1000.width : kMaxContentWidth),
            ),
            sliver: SliverToBoxAdapter(
              child: SearchEntryCard(
                hint: 'ابحث في الأذكار والأدعية…',
                screen: (_) => const AzkarSearchScreen(),
              ),
            ),
          ),
          SliverSafeArea(
            top: false,
            bottom: false,
            sliver: SliverPadding(
              padding: padding,
              sliver: wide
                  ? SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        tile,
                        childCount: items.length,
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
                        childCount: items.length,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
