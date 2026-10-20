import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/utils/constant/app_assets.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Round logo artwork; fills the space it gets, up to 220 design px.
class AlbumArt extends StatelessWidget {
  const AlbumArt({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.min(
          220.radius,
          math.min(c.maxWidth, c.maxHeight) * 0.9,
        );
        return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              padding: EdgeInsets.all(size * 0.18),
              child: Image.asset(
                AppAssets.logo,
                fit: BoxFit.contain,
                cacheWidth: context.cacheExtent(size),
              ),
            )
            .animate()
            .scale(
              begin: const Offset(0.7, 0.7),
              end: const Offset(1.0, 1.0),
              duration: 700.ms,
              delay: 100.ms,
              curve: Curves.elasticOut,
            )
            .fade(duration: 500.ms, delay: 100.ms);
      },
    );
  }
}
