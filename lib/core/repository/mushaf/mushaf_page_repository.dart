import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../connection/concept/end_points.dart';
import '../../models/download_models.dart';
import '../../services/download/file_downloader.dart';
import '../../services/download/storage_paths.dart';

/// Mushaf page fonts (QPC V2, one per page) stored under
/// `<docs>/mushaf_fonts/p<n>.ttf`. Pages 1-[bundledPages] ship with the app.
/// Fonts are downloaded on demand while reading, or all at once through
/// [downloadAll] (sequential, resumable: existing files are skipped).
class MushafPageRepository {
  static const int pageCount = 604;

  /// Pages whose font is bundled as an app font (`qcf_p1`, `qcf_p2`).
  static const int bundledPages = 2;

  final ValueNotifier<PackProgress> progress = ValueNotifier(
    const PackProgress(),
  );
  CancelToken? _allToken;
  final Map<int, Future<File>> _inFlight = {};

  File _file(int page) => File('${AppStorage.mushafDir.path}/p$page.ttf');

  /// The local file when it exists and is non-empty, otherwise null.
  File? localFile(int page) {
    final f = _file(page);
    return f.existsSync() && f.lengthSync() > 0 ? f : null;
  }

  int downloadedCount() {
    final dir = AppStorage.mushafDir;
    if (!dir.existsSync()) return bundledPages;
    return bundledPages +
        dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.ttf'))
            .length;
  }

  int sizeBytes() => AppStorage.dirSize(AppStorage.mushafDir);

  /// Returns the local page file, downloading it first when missing.
  Future<File> getPage(int page) {
    final local = localFile(page);
    if (local != null) return Future.value(local);
    return _inFlight.putIfAbsent(page, () async {
      try {
        return await FileDownloader.download(
          EndPoints.mushafPage(page),
          _file(page),
        );
      } finally {
        _inFlight.remove(page);
      }
    });
  }

  Future<void> downloadAll() async {
    if (progress.value.isRunning) return;
    final token = _allToken = CancelToken();
    var done = downloadedCount();
    progress.value = PackProgress(
      status: PackStatus.running,
      done: done,
      total: pageCount,
    );
    try {
      for (var p = bundledPages + 1; p <= pageCount; p++) {
        if (token.isCancelled) throw const DownloadCancelled();
        if (localFile(p) != null) continue;
        await FileDownloader.download(
          EndPoints.mushafPage(p),
          _file(p),
          cancelToken: token,
        );
        done++;
        progress.value = PackProgress(
          status: PackStatus.running,
          done: done,
          total: pageCount,
        );
      }
      progress.value = const PackProgress.done(pageCount);
    } on DownloadCancelled {
      progress.value = PackProgress(done: downloadedCount(), total: pageCount);
    } on DioException catch (e) {
      progress.value = CancelToken.isCancel(e)
          ? PackProgress(done: downloadedCount(), total: pageCount)
          : PackProgress(
              status: PackStatus.error,
              done: downloadedCount(),
              total: pageCount,
              message: 'تعذّر تحميل المصحف، تأكد من الاتصال وحاول مرة أخرى',
            );
    } catch (e) {
      progress.value = PackProgress(
        status: PackStatus.error,
        done: downloadedCount(),
        total: pageCount,
        message: 'تعذّر تحميل المصحف',
      );
    }
  }

  void cancel() => _allToken?.cancel();

  Future<void> deleteAll() async {
    cancel();
    final dir = AppStorage.mushafDir;
    if (await dir.exists()) await dir.delete(recursive: true);
    progress.value = const PackProgress();
  }

  /// Initial status for UI built before any download was started.
  PackProgress initialStatus() {
    final n = downloadedCount();
    return n >= pageCount
        ? const PackProgress.done(pageCount)
        : PackProgress(done: n, total: n <= bundledPages ? 0 : pageCount);
  }
}
