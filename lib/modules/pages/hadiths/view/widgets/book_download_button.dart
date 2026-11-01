import 'package:flutter/material.dart';

import '../../../../../core/models/download_models.dart';
import '../../../../../core/repository/hadith_cache/hadith_cache_repository.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/service_locator.dart';

/// Per-book download control: idle -> download, running -> progress ring that
/// cancels on tap, done -> "available offline" mark, error -> retry.
class BookDownloadButton extends StatelessWidget {
  const BookDownloadButton({super.key, required this.slug, required this.name});

  final String slug;
  final String name;

  @override
  Widget build(BuildContext context) {
    final repo = sl<HadithCacheRepository>();
    final icon = 22.radius;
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
                  SizedBox.square(
                    dimension: 26.radius,
                    child: CircularProgressIndicator(
                      value: p.fraction,
                      strokeWidth: 2.5,
                      color: AppColors.primary,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  Icon(
                    Icons.close_rounded,
                    size: 13.radius,
                    color: AppColors.primary,
                  ),
                ],
              ),
            );
          case PackStatus.done:
            return Tooltip(
              message: 'محفوظ للقراءة بدون إنترنت',
              child: Padding(
                padding: EdgeInsets.all(12.radius),
                child: Icon(
                  Icons.offline_pin_rounded,
                  size: icon,
                  color: AppColors.secondaryDark,
                ),
              ),
            );
          case PackStatus.error:
            return IconButton(
              tooltip: p.message ?? 'إعادة المحاولة',
              onPressed: () => repo.downloadBook(slug),
              icon: Icon(
                Icons.refresh_rounded,
                size: icon,
                color: AppColors.error,
              ),
            );
          case PackStatus.idle:
            return IconButton(
              tooltip: 'تحميل الكتاب للقراءة بدون إنترنت',
              onPressed: () {
                repo.downloadBook(slug);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('بدأ تحميل كتاب $name')));
              },
              icon: Icon(
                Icons.download_for_offline_outlined,
                color: AppColors.primary,
                size: icon + 2,
              ),
            );
        }
      },
    );
  }
}
