import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../services/download/file_downloader.dart';
import '../../services/download/storage_paths.dart';

/// Per-surah recitation downloads stored at
/// `<docs>/audio/<reciterId>/<moshafId>/<NNN>.mp3`.
///
/// Notifies listeners when a download starts, makes progress (whole percent
/// steps), finishes or is deleted.
class AudioDownloadRepository extends ChangeNotifier {
  final Map<String, double> _active = {};
  final Map<String, CancelToken> _tokens = {};
  final Map<String, String> _errors = {};

  String _key(int reciterId, int moshafId, String fileName) =>
      '$reciterId/$moshafId/$fileName';

  File fileFor(int reciterId, int moshafId, String fileName) =>
      File('${AppStorage.audioDir.path}/$reciterId/$moshafId/$fileName');

  /// The local file when fully downloaded, otherwise null.
  File? localFile(int reciterId, int moshafId, String fileName) {
    final f = fileFor(reciterId, moshafId, fileName);
    return f.existsSync() && f.lengthSync() > 0 ? f : null;
  }

  bool isDownloaded(int reciterId, int moshafId, String fileName) =>
      localFile(reciterId, moshafId, fileName) != null;

  /// 0..1 while downloading (0 until the size is known), null otherwise.
  double? progressOf(int reciterId, int moshafId, String fileName) =>
      _active[_key(reciterId, moshafId, fileName)];

  String? errorOf(int reciterId, int moshafId, String fileName) =>
      _errors[_key(reciterId, moshafId, fileName)];

  Future<bool> download({
    required int reciterId,
    required int moshafId,
    required String server,
    required String fileName,
  }) async {
    final key = _key(reciterId, moshafId, fileName);
    if (_active.containsKey(key)) return false;
    final token = _tokens[key] = CancelToken();
    _active[key] = 0;
    _errors.remove(key);
    notifyListeners();
    try {
      final base = server.endsWith('/') ? server : '$server/';
      var lastPct = -1;
      await FileDownloader.download(
        '$base$fileName'.trim(),
        fileFor(reciterId, moshafId, fileName),
        cancelToken: token,
        onProgress: (received, total) {
          if (total <= 0) return;
          final pct = (received * 100 ~/ total);
          if (pct != lastPct) {
            lastPct = pct;
            _active[key] = received / total;
            notifyListeners();
          }
        },
      );
      return true;
    } on DioException catch (e) {
      if (!CancelToken.isCancel(e)) {
        _errors[key] = e.response?.statusCode == 404
            ? 'هذه السورة غير متوفرة لهذا القارئ'
            : 'تعذّر تحميل السورة';
      }
      return false;
    } catch (_) {
      _errors[key] = 'تعذّر تحميل السورة';
      return false;
    } finally {
      _active.remove(key);
      _tokens.remove(key);
      notifyListeners();
    }
  }

  void cancel(int reciterId, int moshafId, String fileName) =>
      _tokens[_key(reciterId, moshafId, fileName)]?.cancel();

  Future<void> delete(int reciterId, int moshafId, String fileName) async {
    final f = fileFor(reciterId, moshafId, fileName);
    if (await f.exists()) await f.delete();
    notifyListeners();
  }

  /// All downloaded recitation files (for the Downloads screen).
  List<File> allFiles() {
    final dir = AppStorage.audioDir;
    if (!dir.existsSync()) return const [];
    return dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.mp3'))
        .toList();
  }

  int sizeBytes() => AppStorage.dirSize(AppStorage.audioDir);

  Future<void> deleteAll() async {
    for (final t in _tokens.values) {
      t.cancel();
    }
    final dir = AppStorage.audioDir;
    if (await dir.exists()) await dir.delete(recursive: true);
    notifyListeners();
  }
}
