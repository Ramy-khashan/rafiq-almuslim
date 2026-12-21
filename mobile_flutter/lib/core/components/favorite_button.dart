import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../services/favorites/favorites.dart';
import '../utils/constant/app_colors.dart';
import '../utils/functions/responsive.dart';

/// Heart that saves [favorite] to (or removes it from) the favorites.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.favorite,
    this.color,
    this.size,
  });

  /// Built lazily so the item's text is only gathered when tapped.
  final Favorite Function() favorite;
  final Color? color;
  final double? size;

  /// Kind and key identify the item without building it.
  FavoriteKind get _kind => favorite().kind;

  @override
  Widget build(BuildContext context) {
    final f = favorite();
    return ValueListenableBuilder<int>(
      valueListenable: Favorites.revision,
      builder: (context, _, _) {
        final saved = Favorites.contains(f.kind, f.key);
        return IconButton(
          tooltip: saved ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
          onPressed: () async {
            final added = await Favorites.toggle(favorite());
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                  content: Text(
                    added
                        ? 'أُضيفت إلى المفضلة (${_kind.label})'
                        : 'أُزيلت من المفضلة',
                  ),
                ),
              );
          },
          icon: Icon(
            saved ? PhosphorIconsFill.heart : PhosphorIconsRegular.heart,
            color: saved ? AppColors.secondary : color,
            size: size ?? 22.radius,
          ),
        );
      },
    );
  }
}
