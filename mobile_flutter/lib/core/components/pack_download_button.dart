import 'package:flutter/foundation.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';

import '../models/download_models.dart';
import '../utils/constant/app_colors.dart';
import '../utils/functions/responsive.dart';

/// Download control for one pack: idle -> download, running -> progress ring
/// that cancels on tap, done -> "available offline" mark, error -> retry.
class PackDownloadButton extends StatelessWidget {
  const PackDownloadButton({
    super.key,
    required this.progress,
    required this.onDownload,
    this.onCancel,
    this.downloadTooltip = 'تحميل للاستخدام بدون إنترنت',
    this.startedMessage,
  });

  final ValueListenable<PackProgress> progress;
  final VoidCallback onDownload;
  final VoidCallback? onCancel;
  final String downloadTooltip;

  /// Snackbar text when a download starts.
  final String? startedMessage;

  @override
  Widget build(BuildContext context) {
    final icon = 22.radius;
    return ValueListenableBuilder<PackProgress>(
      valueListenable: progress,
      builder: (context, p, _) {
        switch (p.status) {
          case PackStatus.running:
            return IconButton(
              tooltip: 'إيقاف التحميل',
              onPressed: onCancel,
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
                  if (onCancel != null)
                    Icon(
                      PhosphorIconsRegular.x,
                      size: 13.radius,
                      color: AppColors.primary,
                    ),
                ],
              ),
            );
          case PackStatus.done:
            return Tooltip(
              message: 'محفوظ للاستخدام بدون إنترنت',
              child: Padding(
                padding: EdgeInsets.all(12.radius),
                child: Icon(
                  PhosphorIconsFill.checkCircle,
                  size: icon,
                  color: AppColors.secondaryDark,
                ),
              ),
            );
          case PackStatus.error:
            return IconButton(
              tooltip: p.message ?? 'إعادة المحاولة',
              onPressed: onDownload,
              icon: Icon(
                PhosphorIconsRegular.arrowClockwise,
                size: icon,
                color: AppColors.error,
              ),
            );
          case PackStatus.idle:
            return IconButton(
              tooltip: downloadTooltip,
              onPressed: () {
                onDownload();
                final m = startedMessage;
                if (m != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(m)));
                }
              },
              icon: Icon(
                PhosphorIconsRegular.arrowCircleDown,
                color: AppColors.primary,
                size: icon + 2,
              ),
            );
        }
      },
    );
  }
}
