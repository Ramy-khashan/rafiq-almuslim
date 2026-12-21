import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/arabic_search.dart';
import '../../../../core/utils/functions/responsive.dart';

/// Tappable "search" bar at the top of a list screen; opens [screen].
class SearchEntryCard extends StatelessWidget {
  const SearchEntryCard({super.key, required this.hint, required this.screen});

  final String hint;
  final WidgetBuilder screen;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.height),
      child: Material(
        color: palette.card,
        borderRadius: BorderRadius.circular(16.radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.radius),
          onTap: () =>
              Navigator.of(context).push(MaterialPageRoute(builder: screen)),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14.width,
              vertical: 13.height,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.radius),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  PhosphorIconsRegular.magnifyingGlass,
                  color: AppColors.primary,
                  size: 22.radius,
                ),
                SizedBox(width: 10.width),
                Expanded(
                  child: Text(
                    hint,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontSize: 14.fontSize,
                      color: palette.textSub,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Search field used in the app bar of the search screens.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontFamily: AppFonts.kitab, fontSize: 16.fontSize),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontFamily: AppFonts.kitab, fontSize: 15.fontSize),
        border: InputBorder.none,
        suffixIcon: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'مسح',
                  icon: const Icon(PhosphorIconsRegular.x),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

/// [text] with the query words highlighted.
class HighlightedText extends StatelessWidget {
  const HighlightedText(
    this.text, {
    super.key,
    required this.query,
    required this.style,
    this.maxLines,
  });

  final String text;
  final ArabicSearch query;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var i = 0;
    for (final (s, e) in query.ranges(text)) {
      if (s > i) spans.add(TextSpan(text: text.substring(i, s)));
      spans.add(
        TextSpan(
          text: text.substring(s, e),
          style: TextStyle(
            color: AppColors.primaryDark,
            backgroundColor: AppColors.secondary.withValues(alpha: 0.35),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      i = e;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// Centered icon + message for empty / initial states.
class SearchMessage extends StatelessWidget {
  const SearchMessage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.radius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 56.radius,
              color: palette.primary.withValues(alpha: 0.5),
            ),
            SizedBox(height: 12.height),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 17.fontSize,
                fontWeight: FontWeight.w700,
                color: palette.text,
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: 6.height),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 13.fontSize,
                  color: palette.textSub,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
