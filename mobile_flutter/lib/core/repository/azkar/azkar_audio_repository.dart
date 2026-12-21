import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../data/azkar_data.dart';
import '../../data/morning_evening_azkar.dart';
import '../../models/download_models.dart';
import '../../services/data_init/data_init_service.dart';
import '../../services/download/file_downloader.dart';
import '../../services/download/storage_paths.dart';
import '../../utils/functions/shared_preferance_utils.dart';

/// Azkar recordings saved for offline listening, one file per zikr
/// (`azkar_audio/<id>.mp3`). Downloads are grouped in packs: one category,
/// morning & evening, or all of them.
class AzkarAudioRepository {
  static const String morningEvening = 'me';
  static const String all = 'all';

  final Map<String, ValueNotifier<PackProgress>> _progress = {};
  final Map<String, CancelToken> _cancels = {};

  Directory get _dir => Directory('${AppStorage.root.path}/azkar_audio');

  /// The saved recording of zikr [id], if downloaded.
  File? fileFor(int? id) {
    if (id == null) return null;
    final f = File('${_dir.path}/$id.mp3');
    return f.existsSync() ? f : null;
  }

  static String categoryKey(int categoryId) =>
      'cat_${MorningEveningAzkar.sourceOf(categoryId)}';

  /// Hisn al-Muslim categories in pack [key].
  static List<int> categoriesOf(String key) {
    if (key == all) {
      return [for (var i = 1; i <= AzkarData.categoryCount; i++) i];
    }
    if (key == morningEvening) return const [MorningEveningAzkar.morningId];
    return [int.parse(key.substring(4))];
  }

  String _doneKey(String key) => 'azkar_audio_done_$key';

  bool isDownloaded(String key) =>
      PreferenceUtils.getBool(_doneKey(key)) ||
      (key != all && PreferenceUtils.getBool(_doneKey(all)));

  ValueNotifier<PackProgress> progressFor(String key) => _progress.putIfAbsent(
    key,
    () => ValueNotifier(
      isDownloaded(key) ? const PackProgress.done() : const PackProgress(),
    ),
  );

  /// Downloads every recording of pack [key]; files already saved are
  /// skipped, so a stopped download resumes.
  Future<void> download(String key) async {
    final notifier = progressFor(key);
    if (notifier.value.isRunning) return;
    final cancel = _cancels[key] = CancelToken();
    notifier.value = const PackProgress(status: PackStatus.running);
    try {
      final urls = <int, String>{};
      for (final c in categoriesOf(key)) {
        if (cancel.isCancelled) throw const DownloadCancelled();
        for (final z in await DataInitService.instance.getAzkar(c)) {
          final url = z.aUDIO?.trim() ?? '';
          if (z.iD != null && url.isNotEmpty) urls[z.iD!] = url;
        }
      }
      var done = 0;
      notifier.value = PackProgress(
        status: PackStatus.running,
        total: urls.length,
      );
      for (final e in urls.entries) {
        if (cancel.isCancelled) throw const DownloadCancelled();
        final f = File('${_dir.path}/${e.key}.mp3');
        if (!f.existsSync()) {
          await FileDownloader.download(e.value, f, cancelToken: cancel);
        }
        notifier.value = PackProgress(
          status: PackStatus.running,
          done: ++done,
          total: urls.length,
        );
      }
      await PreferenceUtils.setBool(_doneKey(key), true);
      notifier.value = PackProgress.done(urls.length);
    } catch (e) {
      notifier.value = cancel.isCancelled || e is DownloadCancelled
          ? const PackProgress()
          : const PackProgress(
              status: PackStatus.error,
              message: 'تعذّر التحميل، حاول مرة أخرى',
            );
      if (!cancel.isCancelled) debugPrint('Azkar audio $key failed: $e');
    } finally {
      _cancels.remove(key);
    }
  }

  void cancel(String key) => _cancels[key]?.cancel();

  int sizeBytes() => AppStorage.dirSize(_dir);

  /// Removes every saved recording.
  Future<void> deleteAll() async {
    try {
      if (_dir.existsSync()) await _dir.delete(recursive: true);
    } catch (_) {}
    for (final k in PreferenceUtils.getAll().keys.toList()) {
      if (k.startsWith('azkar_audio_done_')) await PreferenceUtils.remove(k);
    }
    for (final n in _progress.values) {
      n.value = const PackProgress();
    }
  }
}
