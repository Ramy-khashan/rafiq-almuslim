import 'package:flutter/material.dart';

import '../../../../../core/components/pack_download_button.dart';
import '../../../../../core/repository/hadith_cache/hadith_cache_repository.dart';
import '../../../../../core/utils/functions/service_locator.dart';

/// Per-book download control of a hadith book.
class BookDownloadButton extends StatelessWidget {
  const BookDownloadButton({super.key, required this.slug, required this.name});

  final String slug;
  final String name;

  @override
  Widget build(BuildContext context) {
    final repo = sl<HadithCacheRepository>();
    return PackDownloadButton(
      progress: repo.progressFor(slug),
      onDownload: () => repo.downloadBook(slug),
      onCancel: () => repo.cancel(slug),
      downloadTooltip: 'تحميل الكتاب للقراءة بدون إنترنت',
      startedMessage: 'بدأ تحميل كتاب $name',
    );
  }
}
