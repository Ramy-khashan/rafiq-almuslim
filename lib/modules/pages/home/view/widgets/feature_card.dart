import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/home_models.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// The main shortcut (the Mushaf), full width: teal tile with a faint gold
/// eight-point-star pattern and the glyph in a gold ring.
class HeroFeatureTile extends StatelessWidget {
  const HeroFeatureTile({
    super.key,
    required this.feature,
    required this.onTap,
  });

  final FeatureModel feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24.radius);
    final ring = 64.radius;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      button: true,
      label: '${feature.name}، ${feature.subtitle}',
      excludeSemantics: true,
      child: Material(
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        elevation: 3,
        shadowColor: AppColors.primary.withValues(alpha: 0.35),
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                Color(0xFF06797A),
                AppColors.primary,
                AppColors.primaryDark,
              ],
              stops: [0, 0.5, 1],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            splashColor: AppColors.secondary.withValues(alpha: 0.2),
            child: Stack(
              children: [
                // Pattern on the far (end) side, fading towards the text.
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: 170.width,
                  child: ShaderMask(
                    shaderCallback: (r) => LinearGradient(
                      colors: rtl
                          ? const [Colors.white, Colors.transparent]
                          : const [Colors.transparent, Colors.white],
                    ).createShader(r),
                    blendMode: BlendMode.dstIn,
                    child: const CustomPaint(painter: _StarPatternPainter()),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.width,
                    vertical: 20.height,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: ring,
                        height: ring,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.8),
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: FaIcon(
                          feature.icon,
                          size: 28.radius,
                          color: AppColors.secondaryLight,
                        ),
                      ),
                      SizedBox(width: 16.width),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              feature.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppFonts.kitab,
                                fontSize: 24.fontSize,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4.height),
                            Text(
                              feature.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppFonts.kitab,
                                fontSize: 14.fontSize,
                                height: 1.4,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// A secondary shortcut: icon in a soft teal square, name beneath.
class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.feature, required this.onTap});

  final FeatureModel feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDarkTheme;
    final radius = BorderRadius.circular(20.radius);
    final box = 52.radius;
    return Semantics(
      button: true,
      label: '${feature.name}، ${feature.subtitle}',
      excludeSemantics: true,
      child: Material(
        color: palette.card,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        elevation: dark ? 0 : 1,
        shadowColor: AppColors.primary.withValues(alpha: 0.2),
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.primary.withValues(alpha: 0.12),
          child: Container(
            constraints: BoxConstraints(minHeight: 48.radius),
            padding: EdgeInsets.symmetric(
              horizontal: 8.width,
              vertical: 16.height,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: dark
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: box,
                  height: box,
                  decoration: BoxDecoration(
                    color: palette.primaryBg,
                    borderRadius: BorderRadius.circular(16.radius),
                  ),
                  alignment: Alignment.center,
                  child: FaIcon(
                    feature.icon,
                    size: 22.radius,
                    color: palette.primary,
                  ),
                ),
                SizedBox(height: 10.height),
                Text(
                  feature.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 15.fontSize,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: palette.text,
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

/// Faint gold eight-point stars (two overlapping squares) in a lattice.
class _StarPatternPainter extends CustomPainter {
  const _StarPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.secondary.withValues(alpha: 0.2);
    const cell = 36.0;
    const half = cell * 0.3;
    var row = 0;
    for (var y = 0.0; y < size.height + cell; y += cell, row++) {
      for (
        var x = row.isOdd ? cell / 2 : 0.0;
        x < size.width + cell;
        x += cell
      ) {
        for (final a in const [0.0, math.pi / 4]) {
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(a);
          canvas.drawRect(const Rect.fromLTRB(-half, -half, half, half), paint);
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(_StarPatternPainter old) => false;
}
