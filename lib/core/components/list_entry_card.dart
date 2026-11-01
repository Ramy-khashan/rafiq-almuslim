import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/color_model.dart';
import '../utils/constant/app_colors.dart';
import '../utils/constant/app_fonts.dart';
import '../utils/functions/responsive.dart';

/// A row in a browsable list (hadith books, azkar categories): the same calm
/// card for every row, an icon square saying what the item is, the title, an
/// optional detail line and an optional trailing control.
class ListEntryCard extends StatelessWidget {
  const ListEntryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.maxLines,
    this.index = 0,
  });

  final FaIconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  /// Title line limit for fixed-height grid cells; null in lists.
  final int? maxLines;

  /// Position in the list, for the short entrance on the first screenful.
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDarkTheme;
    final radius = BorderRadius.circular(18.radius);
    final box = 46.radius;
    Widget card = Padding(
      padding: EdgeInsets.only(bottom: 10.height),
      child: Material(
        color: palette.card,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        elevation: dark ? 0 : 0.6,
        shadowColor: AppColors.primary.withValues(alpha: 0.18),
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.primary.withValues(alpha: 0.1),
          child: Container(
            constraints: BoxConstraints(minHeight: 64.radius),
            padding: EdgeInsetsDirectional.fromSTEB(
              12.width,
              12.height,
              trailing == null ? 16.width : 4.width,
              12.height,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: dark
                    ? Colors.white.withValues(alpha: 0.07)
                    : AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: box,
                  height: box,
                  decoration: BoxDecoration(
                    color: palette.primaryBg,
                    borderRadius: BorderRadius.circular(14.radius),
                  ),
                  alignment: Alignment.center,
                  child: FaIcon(icon, size: 19.radius, color: palette.primary),
                ),
                SizedBox(width: 14.width),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: maxLines,
                        overflow: maxLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppFonts.kitab,
                          fontSize: 17.fontSize,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                          color: palette.text,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 2.height),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppFonts.kitab,
                            fontSize: 13.fontSize,
                            height: 1.3,
                            color: palette.textSub,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
    // A short fade for the first screenful only; none when animations are off.
    if (!MediaQuery.disableAnimationsOf(context) && index < 10) {
      card = card.animate(delay: (index * 35).ms).fade(duration: 300.ms);
    }
    return card;
  }
}
