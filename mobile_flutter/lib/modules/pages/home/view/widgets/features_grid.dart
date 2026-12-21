import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_layout.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/home_cubit.dart';
import 'feature_card.dart';
import 'section_title.dart';

/// Feature shortcuts as a small bento grid: the Mushaf as a full-width tile,
/// the other features in rows of two equal tiles beneath it.
class FeaturesGrid extends StatelessWidget {
  const FeaturesGrid({super.key});

  @override
  Widget build(BuildContext context) {
    const features = HomeCubit.features;
    final gap = 12.width;
    void open(int i) => RouterHandler.navigate(context, features[i].routeName);

    Widget grid = Column(
      children: [
        HeroFeatureTile(feature: features.first, onTap: () => open(0)),
        SizedBox(height: gap),
        // The other features two to a row.
        for (var row = 1; row < features.length; row += 2) ...[
          if (row > 1) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A last tile on its own takes the whole row.
                for (var i = row; i < row + 2 && i < features.length; i++) ...[
                  if (i > row) SizedBox(width: gap),
                  Expanded(
                    child: FeatureTile(
                      feature: features[i],
                      onTap: () => open(i),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );

    // One entrance moment, skipped when the user turned animations off.
    if (!MediaQuery.disableAnimationsOf(context)) {
      grid = grid
          .animate()
          .fade(duration: 450.ms, delay: 150.ms)
          .slideY(begin: 0.04, end: 0, duration: 450.ms, curve: Curves.easeOut);
    }

    return SliverPadding(
      padding: context.contentPadding(
        bottom: AppLayout.navBarBottomPadding(context),
        maxWidth: kHomeMaxWidth,
      ),
      sliver: SliverToBoxAdapter(child: grid),
    );
  }
}
