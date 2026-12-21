import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/components/confirm_dialog.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/audio_download/audio_download_repository.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/services/download/storage_paths.dart';
import '../../../../../core/services/prayer/azan_voices.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../pages/audio_player/controller/audio_player_cubit.dart';
import 'download_card.dart';

/// Every downloaded recitation, one row each: listen offline or delete.
/// The folder scan is refreshed at most once a second while downloads run.
class AudioDownloadsTile extends StatefulWidget {
  const AudioDownloadsTile({
    super.key,
    required this.repository,
    required this.onDeleteAll,
  });

  final AudioDownloadRepository repository;
  final VoidCallback onDeleteAll;

  @override
  State<AudioDownloadsTile> createState() => _AudioDownloadsTileState();
}

class _AudioDownloadsTileState extends State<AudioDownloadsTile> {
  List<RecitationInfo>? _list;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    widget.repository.addListener(_changed);
    _scan();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.repository.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (_debounce?.isActive ?? false) return;
    _debounce = Timer(const Duration(seconds: 1), _scan);
  }

  Future<void> _scan() async {
    final list = await widget.repository.recitations();
    if (mounted) setState(() => _list = list);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final list = _list ?? const <RecitationInfo>[];
    if (list.isEmpty) {
      return DownloadCard(
        child: ListTile(
          leading: const DownloadIconBadge(PhosphorIconsRegular.headphones),
          title: Text(
            'لا توجد تلاوات محمّلة',
            style: AppTextStyles.titleMedium(context, color: palette.text),
          ),
          subtitle: Text(
            'افتح أي قارئ واضغط «تحميل الكل» لتحميل المصحف كامل بصوته والاستماع بدون إنترنت.',
            style: AppTextStyles.bodySmall(context, color: palette.textSub),
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final info in list)
          _RecitationRow(info: info, repository: widget.repository),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: widget.onDeleteAll,
            icon: const Icon(PhosphorIconsRegular.broom),
            label: const Text('حذف كل التلاوات'),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
          ),
        ),
      ],
    );
  }
}

class _RecitationRow extends StatelessWidget {
  const _RecitationRow({required this.info, required this.repository});

  final RecitationInfo info;
  final AudioDownloadRepository repository;

  void _play(BuildContext context) {
    final surahs = repository.downloadedSurahs(info);
    if (surahs.isEmpty) return;
    AudioPlayerCubit.get(context).open(
      AudioPlayerArgs(
        index: 0,
        serverLink: info.server,
        surahs: surahs,
        reciterId: info.reciterId,
        moshafId: info.moshafId,
        reciterName: info.reciterName,
      ),
    );
    RouterHandler.navigate(context, AppRouterKeys.audioPlayer);
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'حذف التلاوة',
      body: 'سيتم حذف سور ${info.reciterName} المحمّلة من الجهاز.',
    );
    if (ok) await repository.deleteRecitation(info.reciterId, info.moshafId);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final have = repository.downloadedCount(info);
    final total = info.surahs.length;
    final bulk = repository.bulkProgress(info.reciterId, info.moshafId);
    final size = AppStorage.formatBytes(
      repository.sizeOf(info.reciterId, info.moshafId),
    );
    final count = info.server.isEmpty
        ? '${convertToArabic(have.toString())} سورة'
        : '${convertToArabic((bulk?.done ?? have).toString())} / ${convertToArabic(total.toString())} سورة';
    return DownloadCard(
      child: ListTile(
        onTap: () => _play(context),
        leading: const DownloadIconBadge(PhosphorIconsRegular.headphones),
        title: Text(
          info.reciterName,
          style: AppTextStyles.titleMedium(context, color: palette.text),
        ),
        subtitle: Text(
          [
            if (info.moshafName.isNotEmpty) info.moshafName,
            bulk != null ? 'جارٍ التحميل $count' : count,
            size,
          ].join(' · '),
          style: AppTextStyles.bodySmall(context, color: palette.textSub),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'استماع',
              onPressed: () => _play(context),
              icon: const Icon(PhosphorIconsFill.playCircle),
              color: AppColors.primary,
            ),
            IconButton(
              tooltip: 'حذف',
              onPressed: () => _delete(context),
              icon: const Icon(PhosphorIconsRegular.trash),
              color: AppColors.error,
            ),
          ],
        ),
      ),
    );
  }
}

/// Downloaded azan voices: count, size and "delete all".
class AzanVoicesDownloadsTile extends StatelessWidget {
  const AzanVoicesDownloadsTile({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final voices = AzanVoices.instance;
    return ListenableBuilder(
      listenable: voices,
      builder: (context, _) {
        final n = voices.downloadedCount();
        return DownloadCard(
          child: ListTile(
            leading: const DownloadIconBadge(PhosphorIconsRegular.userSound),
            title: Text(
              'أصوات الأذان',
              style: AppTextStyles.titleMedium(context, color: palette.text),
            ),
            subtitle: Text(
              n == 0
                  ? 'اختر صوت المؤذن من الإعدادات ← تنبيهات مواقيت الصلاة.'
                  : '${convertToArabic(n.toString())} صوت - ${AppStorage.formatBytes(voices.sizeBytes())}',
              style: AppTextStyles.bodySmall(context, color: palette.textSub),
            ),
            trailing: n == 0
                ? null
                : IconButton(
                    tooltip: 'حذف الكل',
                    icon: const Icon(PhosphorIconsRegular.trash),
                    color: AppColors.error,
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'حذف أصوات الأذان',
                        body: 'سيُستخدم الأذان الافتراضي حتى تحمّل صوتًا آخر.',
                      );
                      if (ok) await voices.deleteAll();
                    },
                  ),
          ),
        );
      },
    );
  }
}
