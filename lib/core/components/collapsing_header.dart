import 'package:flutter/material.dart';

import '../models/color_model.dart';
import '../utils/constant/app_assets.dart';
import '../utils/constant/app_colors.dart';
import '../utils/constant/app_text_styles.dart';
import '../utils/functions/responsive.dart';

/// Pinned, collapsing gradient header used by the tab screens.
///
/// The background shows either a faded [icon] or the mosque silhouette.
class CollapsingHeader extends StatelessWidget {
  const CollapsingHeader({
    super.key,
    required this.title,
    this.icon,
    this.expandedHeight = 120,
    this.leading,
  });

  final String title;

  /// Faded background icon; the mosque image is used when null.
  final IconData? icon;
  final double expandedHeight;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    return SliverAppBar(
      expandedHeight: expandedHeight.height,
      pinned: true,
      automaticallyImplyLeading: false,
      leading: leading,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        titlePadding: EdgeInsetsDirectional.only(bottom: 14.height),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.headlineLarge(context, color: Colors.white),
        ),
        background: DecoratedBox(
          decoration: BoxDecoration(gradient: context.palette.header),
          child: icon != null
              ? Align(
                  alignment: Alignment.bottomCenter,
                  child: Opacity(
                    opacity: 0.07,
                    child: Icon(icon, size: 140.radius, color: Colors.white),
                  ),
                )
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: Opacity(
                    opacity: dark ? 0.06 : 0.08,
                    child: Image.asset(
                      AppAssets.mosqueImage,
                      height: 80.height,
                      width: double.infinity,
                      cacheHeight: context.cacheExtent(80.height),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
