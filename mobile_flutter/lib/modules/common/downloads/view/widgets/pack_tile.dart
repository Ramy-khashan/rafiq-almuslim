import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/download_models.dart';
import '../../../../../core/services/download/storage_paths.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../mixins/pack_progress_mixin.dart';
import 'download_card.dart';

/// A pack row driven by a [PackProgress] notifier.
class PackTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final ValueNotifier<PackProgress> progress;
  final String Function() sizeLabel;
  final Future<int> Function()? asyncSize;
  final VoidCallback onDownload;
  final VoidCallback? onCancel;
  final VoidCallback onDelete;

  const PackTile({
    super.key,
    required this.icon,
    required this.title,
    required this.progress,
    required this.sizeLabel,
    required this.onDownload,
    required this.onDelete,
    this.asyncSize,
    this.onCancel,
  });

  @override
  State<PackTile> createState() => _PackTileState();
}

class _PackTileState extends State<PackTile> with PackProgressMixin {
  @override
  ValueNotifier<PackProgress> get progressNotifier => widget.progress;

  @override
  Future<int> Function()? get asyncSizeLookup => widget.asyncSize;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final palette = context.palette;
    final small = AppTextStyles.bodySmall(context, color: palette.textSub);
    final sizeText = p.isDone || p.done > 0 ? widget.sizeLabel() : '';
    return DownloadCard(
      child: Column(
        children: [
          ListTile(
            leading: DownloadIconBadge(widget.icon),
            title: Text(
              widget.title,
              style: AppTextStyles.titleMedium(context, color: palette.text),
            ),
            subtitle: Row(
              children: [
                Flexible(
                  child: Text(
                    statusText + (sizeText.isEmpty ? '' : ' - $sizeText'),
                    style: p.isError
                        ? small.copyWith(color: AppColors.error)
                        : small,
                  ),
                ),
                if (asyncSize != null)
                  FutureBuilder<int>(
                    future: asyncSize,
                    builder: (context, s) => Text(
                      s.hasData ? ' - ${AppStorage.formatBytes(s.data!)}' : '',
                      style: small,
                    ),
                  ),
              ],
            ),
            trailing: _trailing(p),
          ),
          if (p.isRunning)
            Padding(
              padding: EdgeInsets.fromLTRB(16.width, 0, 16.width, 12.height),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.radius),
                child: LinearProgressIndicator(
                  value: p.fraction,
                  minHeight: 5.height,
                  color: AppColors.primary,
                  backgroundColor: palette.primaryBg,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _trailing(PackProgress p) {
    if (p.isRunning) {
      return widget.onCancel == null
          ? SizedBox(
              width: 24.radius,
              height: 24.radius,
              child: const CircularProgressIndicator(strokeWidth: 2.5),
            )
          : IconButton(
              tooltip: 'إيقاف',
              icon: const Icon(PhosphorIconsRegular.stopCircle),
              color: AppColors.primary,
              onPressed: widget.onCancel,
            );
    }
    if (p.isDone || (p.done > 0 && p.status == PackStatus.idle)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!p.isDone)
            IconButton(
              tooltip: 'متابعة التحميل',
              icon: const Icon(PhosphorIconsRegular.downloadSimple),
              color: AppColors.primary,
              onPressed: widget.onDownload,
            ),
          IconButton(
            tooltip: 'حذف',
            icon: const Icon(PhosphorIconsRegular.trash),
            color: AppColors.error,
            onPressed: widget.onDelete,
          ),
        ],
      );
    }
    return IconButton(
      tooltip: p.isError ? 'إعادة المحاولة' : 'تحميل',
      icon: Icon(p.isError ? PhosphorIconsRegular.arrowClockwise : PhosphorIconsRegular.downloadSimple),
      color: AppColors.primary,
      onPressed: widget.onDownload,
    );
  }
}
