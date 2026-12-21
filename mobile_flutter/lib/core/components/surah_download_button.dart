import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/color_model.dart';
import '../repository/audio_download/audio_download_repository.dart';
import '../utils/constant/app_colors.dart';
import '../utils/functions/responsive.dart';
import '../utils/functions/service_locator.dart';
import 'confirm_dialog.dart';

/// Download / progress / delete control for one surah of a recitation.
class SurahDownloadButton extends StatelessWidget {
  const SurahDownloadButton({
    super.key,
    required this.reciterId,
    required this.moshafId,
    required this.server,
    required this.fileName,
    this.color,
  });

  final int reciterId;
  final int moshafId;
  final String server;
  final String fileName;

  /// Foreground colour; defaults to the primary / secondary-text colours.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final repo = sl<AudioDownloadRepository>();
    final fg = color ?? AppColors.primary;
    final ring = 24.radius;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final progress = repo.progressOf(reciterId, moshafId, fileName);
        if (progress != null) {
          return IconButton(
            tooltip: 'إيقاف التحميل',
            onPressed: () => repo.cancel(reciterId, moshafId, fileName),
            icon: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: ring,
                  height: ring,
                  child: CircularProgressIndicator(
                    value: progress > 0 ? progress : null,
                    strokeWidth: 2.5,
                    color: fg,
                    backgroundColor: fg.withValues(alpha: 0.2),
                  ),
                ),
                Icon(PhosphorIconsRegular.x, size: 12.radius, color: fg),
              ],
            ),
          );
        }
        if (repo.isDownloaded(reciterId, moshafId, fileName)) {
          return IconButton(
            tooltip: 'محمّلة - اضغط للحذف',
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: 'حذف التلاوة المحمّلة',
                body: 'هل تريد حذف هذه السورة من الجهاز؟',
              );
              if (ok) await repo.delete(reciterId, moshafId, fileName);
            },
            icon: Icon(PhosphorIconsRegular.checkCircle, color: fg, size: 24.radius),
          );
        }
        final error = repo.errorOf(reciterId, moshafId, fileName);
        return IconButton(
          tooltip: error ?? 'تحميل السورة',
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final ok = await repo.download(
              reciterId: reciterId,
              moshafId: moshafId,
              server: server,
              fileName: fileName,
            );
            if (!ok) {
              final msg = repo.errorOf(reciterId, moshafId, fileName);
              if (msg != null) {
                messenger.showSnackBar(SnackBar(content: Text(msg)));
              }
            }
          },
          icon: Icon(
            error == null ? PhosphorIconsRegular.downloadSimple : PhosphorIconsRegular.arrowClockwise,
            size: 24.radius,
            color: error != null
                ? AppColors.error
                : color ?? context.palette.textSub,
          ),
        );
      },
    );
  }
}
