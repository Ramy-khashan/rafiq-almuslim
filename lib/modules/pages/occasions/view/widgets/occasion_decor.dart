import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/services/worship/islamic_occasions.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../ramadan/view/widgets/ramadan_decor.dart';

/// Festive Eid sky: a garland of small flags across the top, stars and a
/// crescent, in a band at most [bandHeight] tall.
class EidSkyPainter extends CustomPainter {
  const EidSkyPainter({this.bandHeight = 150});

  final double bandHeight;

  static const _flags = [
    AppColors.secondary,
    Color(0xFFFFFFFF),
    Color(0xFF3FA7A8),
    Color(0xFFFFD98A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final h = math.min(size.height, bandHeight);
    final rnd = math.Random(11);
    final star = Paint()..color = Colors.white.withValues(alpha: 0.55);
    for (var i = 0; i < 20; i++) {
      canvas.drawCircle(
        Offset(
          rnd.nextDouble() * size.width,
          h * 0.25 + rnd.nextDouble() * h * 0.6,
        ),
        rnd.nextDouble() * 1.3 + 0.4,
        star,
      );
    }
    // Garland: a sagging string with triangular flags.
    final string = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final sag = h * 0.16;
    double y(double x) => h * 0.06 + sag * math.sin(math.pi * x / size.width);
    final path = Path()..moveTo(0, y(0));
    for (var x = 0.0; x <= size.width; x += 4) {
      path.lineTo(x, y(x));
    }
    canvas.drawPath(path, string);
    final count = (size.width / 26).floor();
    final w = size.width / count;
    for (var i = 0; i < count; i++) {
      final x = w * i + w / 2;
      final top = y(x);
      final flag = Path()
        ..moveTo(x - w * 0.32, top)
        ..lineTo(x + w * 0.32, top)
        ..lineTo(x, top + w * 0.6)
        ..close();
      canvas.drawPath(
        flag,
        Paint()..color = _flags[i % _flags.length].withValues(alpha: 0.85),
      );
    }
    // Crescent at the left, below the garland.
    final c = Offset(h * 0.3, h * 0.45);
    final r = h * 0.1;
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: c, radius: r)),
        Path()..addOval(
          Rect.fromCircle(
            center: c.translate(r * 0.45, -r * 0.2),
            radius: r * 0.9,
          ),
        ),
      ),
      Paint()..color = RamadanColors.glow,
    );
  }

  @override
  bool shouldRepaint(EidSkyPainter old) => old.bandHeight != bandHeight;
}

/// The occasion's painter: Eid flags, Ramadan lanterns, or stars only.
CustomPainter occasionPainter(Occasion o) => o.isEid
    ? const EidSkyPainter()
    : o == Occasion.ramadan
    ? const RamadanSkyPainter()
    : const RamadanSkyPainter(lanternX: []);

/// Night banner with the occasion's title and subtitle.
class OccasionBanner extends StatelessWidget {
  const OccasionBanner({
    super.key,
    required this.occasion,
    required this.title,
    required this.subtitle,
    this.child,
  });

  final Occasion occasion;
  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.radius),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: RamadanColors.gradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: occasionPainter(occasion)),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20.width,
                84.height,
                20.width,
                18.height,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontWeight: FontWeight.w800,
                      fontSize: 26.fontSize,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontSize: 15.fontSize,
                      height: 1.6,
                      color: RamadanColors.glow,
                    ),
                  ),
                  if (child != null) ...[SizedBox(height: 14.height), child!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
