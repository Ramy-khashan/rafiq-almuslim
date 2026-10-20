import 'package:flutter/material.dart';

import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_layout.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/home_cubit.dart';
import 'feature_card.dart';
import 'section_title.dart';

/// Feature shortcuts: 2 columns on phones, 4 on landscape phones / tablets.
class FeaturesGrid extends StatelessWidget {
  const FeaturesGrid({super.key});

  @override
  Widget build(BuildContext context) {
    const features = HomeCubit.features;
    final columns = context.byDevice(
      mobilePortrait: 2,
      mobileLandscape: 4,
      tabletPortrait: 4,
    );
    final gap = 16.width;
    return SliverPadding(
      padding: context.contentPadding(
        bottom: AppLayout.navBarBottomPadding(context),
        maxWidth: kHomeMaxWidth,
      ),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => FeatureCard(
            feature: features[index],
            index: index,
            onTap: () =>
                RouterHandler.navigate(context, features[index].routeName),
          ),
          childCount: features.length,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
        ),
      ),
    );
  }
}
