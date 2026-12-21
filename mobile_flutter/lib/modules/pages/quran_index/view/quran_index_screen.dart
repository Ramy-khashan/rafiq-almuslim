import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/components/collapsing_header.dart';
import '../../../../core/data/surah_head_data.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/utils/functions/responsive.dart';
import 'widgets/surah_index_tile.dart';

/// Surah index of the text reader: a fixed-extent list on phones, a
/// two-column grid on wide screens.
class QuranIndexScreen extends StatelessWidget {
  const QuranIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final surahs = SurahHeadData.surahhead;
    final wide = context.isLargeScreen || context.isLandscape;
    Widget tile(BuildContext context, int index) =>
        SurahIndexTile(index: index, surah: surahs[index]);
    final delegate = SliverChildBuilderDelegate(
      tile,
      childCount: surahs.length,
    );
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          CollapsingHeader(
            title: 'القرآن الكريم',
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
            padding: context.contentPadding(
              top: 14.height,
              bottom: 40.height,
              maxWidth: wide ? 1000 : kMaxContentWidth,
            ),
            sliver: wide
                ? SliverGrid(
                    delegate: delegate,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10.width,
                      mainAxisExtent: 84.height * context.textFactor,
                    ),
                  )
                // Every row has the same shape: measure one, skip the rest.
                : SliverPrototypeExtentList(
                    delegate: delegate,
                    prototypeItem: SurahIndexTile(
                      index: 0,
                      surah: surahs.first,
                      animated: false,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
