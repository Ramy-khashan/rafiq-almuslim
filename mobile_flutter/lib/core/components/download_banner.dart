import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../config/routing/app_router_keys.dart';
import '../models/download_models.dart';
import '../repository/package_handler/router_handler.dart';
import '../services/data_init/data_init_service.dart';
import '../utils/constant/app_colors.dart';
import '../utils/constant/app_text_styles.dart';
import '../models/color_model.dart';
import '../utils/functions/convert_to_arabic.dart';
import '../utils/functions/responsive.dart';

/// Home banner shown while the small text packs (Quran text and Azkar)
/// download, or when they failed and can be retried. Hidden otherwise.
class DownloadBanner extends StatelessWidget {
  const DownloadBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = DataInitService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([svc.quranProgress, svc.azkarProgress]),
      builder: (context, _) {
        final q = svc.quranProgress.value;
        final a = svc.azkarProgress.value;
        final running = q.isRunning || a.isRunning;
        final failed = !running && (q.isError || a.isError);
        if (!running && !failed) return const SizedBox.shrink();

        // Overall fraction: average of the two packs.
        double frac(PackProgress p) => p.isDone ? 1 : (p.fraction ?? 0);
        final overall = (frac(q) + frac(a)) / 2;

        final radius = BorderRadius.circular(16.radius);
        return Padding(
          padding: context.contentPadding(top: 12.height),
          child: Material(
            color: context.palette.primaryBg,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: failed
                  ? () => svc.startBackgroundCache()
                  : () => RouterHandler.navigate(
                      context,
                      AppRouterKeys.downloads,
                    ),
              child: Padding(
                padding: EdgeInsets.all(14.width),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          failed
                              ? PhosphorIconsRegular.cloudSlash
                              : PhosphorIconsFill.cloudArrowDown,
                          color: failed ? AppColors.error : AppColors.primary,
                          size: 24.radius,
                        ),
                        SizedBox(width: 10.width),
                        Expanded(
                          child: Text(
                            failed
                                ? 'تعذّر تحميل المحتوى للاستخدام دون إنترنت - اضغط لإعادة المحاولة'
                                : 'جارٍ تجهيز القرآن والأذكار للاستخدام دون إنترنت ${convertToArabic((overall * 100).floor().toString())}٪',
                            style: AppTextStyles.bodyMedium(
                              context,
                              color: context.palette.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (running) ...[
                      SizedBox(height: 10.height),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4.radius),
                        child: LinearProgressIndicator(
                          value: overall,
                          minHeight: 5.height,
                          color: AppColors.primary,
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.18,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
