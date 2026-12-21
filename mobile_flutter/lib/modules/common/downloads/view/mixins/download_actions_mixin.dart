import 'package:flutter/widgets.dart';

import '../../../../../core/components/confirm_dialog.dart';
import '../../../../../core/components/mushaf_download_action.dart';
import '../../../../../core/repository/audio_download/audio_download_repository.dart';
import '../../../../../core/repository/azkar/azkar_audio_repository.dart';
import '../../../../../core/repository/hadith_cache/hadith_cache_repository.dart';
import '../../../../../core/repository/mushaf/mushaf_page_repository.dart';
import '../../../../../core/repository/tafsir/tafsir_repository.dart';
import '../../../../../core/services/data_init/data_init_service.dart';
import '../../../../../core/utils/functions/service_locator.dart';

/// Download / delete actions of the Downloads screen. Every delete asks for
/// confirmation first.
mixin DownloadActionsMixin<T extends StatefulWidget> on State<T> {
  final DataInitService data = DataInitService.instance;
  final MushafPageRepository mushaf = sl<MushafPageRepository>();
  final HadithCacheRepository hadith = sl<HadithCacheRepository>();
  final AudioDownloadRepository audio = sl<AudioDownloadRepository>();
  final TafsirRepository tafsir = sl<TafsirRepository>();
  final AzkarAudioRepository azkarAudio = sl<AzkarAudioRepository>();

  /// Refreshes the pack statuses from storage.
  void refreshStatuses() {
    data.refreshStatus();
    if (!mushaf.progress.value.isRunning) {
      mushaf.progress.value = mushaf.initialStatus();
    }
  }

  Future<bool> _confirm(String title, String body) =>
      showConfirmDialog(context, title: title, body: body);

  void downloadMushaf() => startMushafDownload(context);

  Future<void> deleteQuranPack() async {
    if (await _confirm(
      'حذف نص القرآن',
      'سيُعاد تحميله عند الحاجة. هل تريد المتابعة؟',
    )) {
      await data.deleteQuranPack();
    }
  }

  Future<void> deleteAzkarPack() async {
    if (await _confirm(
      'حذف الأذكار',
      'سيُعاد تحميلها عند الحاجة. هل تريد المتابعة؟',
    )) {
      await data.deleteAzkarPack();
    }
  }

  Future<void> deleteMushaf() async {
    if (await _confirm(
      'حذف المصحف',
      'سيتم حذف جميع صفحات المصحف المحمّلة من الجهاز.',
    )) {
      await mushaf.deleteAll();
    }
  }

  Future<void> deleteHadithBook(String slug, String name) async {
    if (await _confirm('حذف كتاب $name', 'سيتم حذفه من الجهاز.')) {
      await hadith.deleteBook(slug);
    }
  }

  Future<void> deleteTafsirBook(int id, String name) async {
    if (await _confirm('حذف $name', 'سيتم حذفه من الجهاز.')) {
      await tafsir.delete(id);
    }
  }

  Future<void> deleteAzkarAudio() async {
    if (await _confirm(
      'حذف صوت الأذكار',
      'سيتم حذف كل تسجيلات الأذكار المحمّلة.',
    )) {
      await azkarAudio.deleteAll();
    }
  }

  Future<void> deleteAllAudio() async {
    if (await _confirm(
      'حذف التلاوات',
      'سيتم حذف جميع السور الصوتية المحمّلة.',
    )) {
      await audio.deleteAll();
    }
  }
}
