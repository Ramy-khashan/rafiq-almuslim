import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/components/confirm_dialog.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/repository/audio_download/audio_download_repository.dart';
import '../../../../../core/services/download/storage_paths.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/service_locator.dart';

/// Downloads every surah of this reciter's moshaf for offline listening;
/// shows progress and lets the user stop or delete it.
class RecitationDownloadCard extends StatefulWidget {
  const RecitationDownloadCard({super.key, required this.info});

  final RecitationInfo info;

  @override
  State<RecitationDownloadCard> createState() => _RecitationDownloadCardState();
}

class _RecitationDownloadCardState extends State<RecitationDownloadCard> {
  final AudioDownloadRepository _repo = sl<AudioDownloadRepository>();

  @override
  void initState() {
    super.initState();
    _repo.remember(widget.info);
  }

  Future<void> _start() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await _repo.downloadAll(widget.info);
    if (!mounted) return;
    final have = _repo.downloadedCount(widget.info);
    if (!ok && have < widget.info.surahs.length) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'تم تحميل ${convertToArabic(have.toString())} من ${convertToArabic(widget.info.surahs.length.toString())} سورة. اضغط تحميل للمتابعة.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'حذف التلاوة المحمّلة',
      body: 'سيتم حذف كل سور ${widget.info.reciterName} المحمّلة من الجهاز.',
    );
    if (ok) {
      await _repo.deleteRecitation(widget.info.reciterId, widget.info.moshafId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final info = widget.info;
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final total = info.surahs.length;
        final bulk = _repo.bulkProgress(info.reciterId, info.moshafId);
        final have = bulk?.done ?? _repo.downloadedCount(info);
        final complete = have >= total && total > 0;
        final running = bulk != null;
        final count =
            '${convertToArabic(have.toString())} / ${convertToArabic(total.toString())} سورة';
        final size = have > 0
            ? ' · ${AppStorage.formatBytes(_repo.sizeOf(info.reciterId, info.moshafId))}'
            : '';

        final Widget action;
        if (running) {
          action = _Button(
            label: 'إيقاف',
            icon: PhosphorIconsFill.stop,
            onTap: () => _repo.cancelRecitation(info.reciterId, info.moshafId),
            outlined: true,
          );
        } else if (complete) {
          action = _Button(
            label: 'حذف',
            icon: PhosphorIconsRegular.trash,
            onTap: _delete,
            outlined: true,
            color: AppColors.error,
          );
        } else {
          action = _Button(
            label: have > 0 ? 'إكمال التحميل' : 'تحميل الكل',
            icon: PhosphorIconsRegular.downloadSimple,
            onTap: _start,
          );
        }

        return Container(
          margin: EdgeInsets.only(bottom: 12.height),
          padding: EdgeInsets.all(14.radius),
          decoration: BoxDecoration(
            gradient: palette.verse,
            borderRadius: BorderRadius.circular(20.radius),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.radius),
                    decoration: BoxDecoration(
                      color: palette.primaryBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      complete
                          ? PhosphorIconsFill.checkCircle
                          : PhosphorIconsFill.cloudArrowDown,
                      color: AppColors.primary,
                      size: 24.radius,
                    ),
                  ),
                  SizedBox(width: 12.width),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          complete
                              ? 'المصحف كامل على جهازك'
                              : 'تحميل المصحف كامل بصوت القارئ',
                          style: TextStyle(
                            fontFamily: AppFonts.kitab,
                            fontSize: 15.fontSize,
                            fontWeight: FontWeight.w800,
                            color: palette.text,
                          ),
                        ),
                        Text(
                          complete
                              ? 'استمع بدون إنترنت · $count$size'
                              : '$count$size',
                          style: TextStyle(
                            fontFamily: AppFonts.kitab,
                            fontSize: 12.fontSize,
                            color: palette.textSub,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.width),
                  action,
                ],
              ),
              if (running || (have > 0 && !complete)) ...[
                SizedBox(height: 10.height),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.radius),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : have / total,
                    minHeight: 6,
                    color: AppColors.primary,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({
    required this.label,
    required this.icon,
    required this.onTap,
    this.outlined = false,
    this.color = AppColors.primary,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool outlined;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppFonts.kitab,
      fontSize: 13.fontSize,
      fontWeight: FontWeight.w700,
    );
    final padding = EdgeInsets.symmetric(
      horizontal: 12.width,
      vertical: 8.height,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.radius),
    );
    return outlined
        ? OutlinedButton.icon(
            onPressed: onTap,
            icon: Icon(icon, size: 18.radius),
            label: Text(label, style: style),
            style: OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color.withValues(alpha: 0.6)),
              padding: padding,
              shape: shape,
            ),
          )
        : FilledButton.icon(
            onPressed: onTap,
            icon: Icon(icon, size: 18.radius),
            label: Text(label, style: style),
            style: FilledButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              padding: padding,
              shape: shape,
            ),
          );
  }
}
