import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/color_model.dart';
import '../repository/package_handler/router_handler.dart';
import '../utils/constant/app_text_styles.dart';
import '../utils/functions/responsive.dart';

/// App bar with the app's header gradient, white foreground and an optional
/// back button that follows the reading direction.
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GradientAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.titleStyle,
    this.showBack = true,
    this.onBack,
    this.actions,
    this.bottom,
    this.leadingIconColor,
    this.centerTitle = true,
  }) : assert(title != null || titleWidget != null);

  final String? title;
  final Widget? titleWidget;
  final TextStyle? titleStyle;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool centerTitle;
  final Color? leadingIconColor;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      scrolledUnderElevation: .5,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack ?? () => RouterHandler.pop(context),
              icon: Icon(
                PhosphorIconsRegular.caretLeft,
                color: leadingIconColor ?? Colors.white,
                size: 22.radius,
              ),
            )
          : null,
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(gradient: context.palette.header),
      ),
      title:
          titleWidget ??
          Text(
            title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                titleStyle ??
                AppTextStyles.headlineLarge(context, color: Colors.white),
          ),
      actions: actions,
      bottom: bottom,
    );
  }
}
