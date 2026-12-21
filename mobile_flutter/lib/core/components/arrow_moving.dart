import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../utils/functions/responsive.dart';

/// Round previous/next page button pinned to a bottom corner of a [Stack].
///
/// Placement and icon direction follow the ambient text direction (RTL for
/// Arabic). Animates to nothing when [visible] is false.
class ArrowMovingItem extends StatelessWidget {
  const ArrowMovingItem({
    super.key,
    required this.visible,
    required this.isPrevious,
    required this.onTap,
    this.size = 70,
  });

  final bool visible;

  /// Previous-page arrow when true, next-page arrow otherwise.
  final bool isPrevious;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final side = visible ? size.width : 0.0;
    final offset = 15.width;
    return PositionedDirectional(
      bottom: offset,
      start: isPrevious ? offset : null,
      end: isPrevious ? null : offset,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        width: side,
        height: side,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          shape: BoxShape.circle,
        ),
        child: visible
            ? InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: Icon(
                  isPrevious ? PhosphorIconsRegular.caretLeft : PhosphorIconsRegular.caretRight,
                  size: 24.width,
                  color: Colors.black87,
                ),
              )
            : null,
      ),
    );
  }
}
