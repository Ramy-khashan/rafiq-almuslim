import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/repository/audio_download/audio_download_repository.dart';
import '../../../../../core/services/download/storage_paths.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import 'download_card.dart';

/// Summary of downloaded recitations with a "delete all" action.
class AudioDownloadsTile extends StatelessWidget {
  const AudioDownloadsTile({
    super.key,
    required this.repository,
    required this.onDeleteAll,
  });

  final AudioDownloadRepository repository;
  final VoidCallback onDeleteAll;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final files = repository.allFiles();
        return DownloadCard(
          child: ListTile(
            leading: const DownloadIconBadge(Icons.headphones_rounded),
            title: Text(
              'سور محمّلة',
              style: AppTextStyles.titleMedium(context, color: palette.text),
            ),
            subtitle: Text(
              files.isEmpty
                  ? 'لا توجد سور محمّلة. يمكنك تحميل أي سورة من قائمة القارئ.'
                  : '${convertToArabic(files.length.toString())} سورة - ${AppStorage.formatBytes(repository.sizeBytes())}',
              style: AppTextStyles.bodySmall(context, color: palette.textSub),
            ),
            trailing: files.isEmpty
                ? null
                : IconButton(
                    tooltip: 'حذف الكل',
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: AppColors.error,
                    onPressed: onDeleteAll,
                  ),
          ),
        );
      },
    );
  }
}
