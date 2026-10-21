import 'package:flutter/material.dart';

import '../../../../../core/components/confirm_dialog.dart';
import '../../../../../core/models/download_models.dart';
import '../../../../../core/repository/hadith_cache/hadith_cache_repository.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/service_locator.dart';

/// Per-book download control: idle -> download, running -> progress ring that
/// cancels on tap, done -> check mark that offers deletion, error -> retry.
class BookDownloadButton extends StatelessWidget {
  final String slug;
  final String name;

  /// True when drawn on the solid primary-colour tile (white foreground).
  final bool light;
  const BookDownloadButton({
    super.key,
    required this.slug,
    required this.name,
    required this.light,
  });

  @override
  Widget build(BuildContext context) {
    final repo = sl<HadithCacheRepository>();
    final fg = light ? Colors.white : AppColors.primary;
    final icon = 24.radius;
    return ValueListenableBuilder<PackProgress>(
      valueListenable: repo.progressFor(slug),
      builder: (context, p, _) {
        switch (p.status) {
          case PackStatus.running:
            return IconButton(
              tooltip: 'إيقاف التحميل',
              onPressed: () => repo.cancel(slug),
              icon: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 26.radius,
                    height: 26.radius,
                    child: CircularProgressIndicator(
                      value: p.fraction,
                      strokeWidth: 2.5,
                      color: fg,
                      backgroundColor: fg.withValues(alpha: 0.25),
                    ),
                  ),
                  Icon(Icons.close_rounded, size: 13.radius, color: fg),
                ],
              ),
            );
          case PackStatus.done:
            return SizedBox(width: 10.width,);
            // IconButton(
            //   tooltip: 'تم التحميل - اضغط للحذف',
            //   onPressed: () async {
            //     if (await showConfirmDialog(
            //       context,
            //       title: 'حذف الكتاب المحمّل',
            //       body: 'هل تريد حذف كتاب $name من الجهاز؟',
            //     )) {
            //       await repo.deleteBook(slug);
            //     }
            //   },
            //   icon: Icon(Icons.check_circle_rounded, color: fg, size: icon),
            // );
          case PackStatus.error:
            return IconButton(
              tooltip: p.message ?? 'إعادة المحاولة',
              onPressed: () => repo.downloadBook(slug),
              icon: Icon(
                Icons.refresh_rounded,
                size: icon,
                color: light ? Colors.amber.shade200 : AppColors.error,
              ),
            );
          case PackStatus.idle:
            return IconButton(
              tooltip: 'تحميل الكتاب',
              onPressed: () {
                repo.downloadBook(slug);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('بدأ تحميل كتاب $name')));
              },
              icon: Icon(Icons.download_rounded, color: fg, size: icon),
            );
        }
      },
    );
  }
}
