import 'package:flutter/material.dart';

import '../connection/interfaces/network_info.dart';
import '../repository/mushaf/mushaf_page_repository.dart';
import '../utils/functions/service_locator.dart';

/// Starts the full mushaf download, warning first when the device is on
/// mobile data only (the pack is large).
Future<void> startMushafDownload(BuildContext context) async {
  final repo = sl<MushafPageRepository>();
  if (await sl<NetworkInfo>().isOffline) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('لا يوجد اتصال بالإنترنت')));
    }
    return;
  }
  if (await sl<NetworkInfo>().isMobileOnly) {
    if (!context.mounted) return;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تحميل المصحف كامل'),
        content: const Text(
          'حجم المصحف كبير وقد يستهلك باقة الإنترنت. يُفضّل التحميل عبر شبكة Wi-Fi. هل تريد المتابعة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    if (go != true) return;
  }
  repo.downloadAll();
}
