import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../models/audio_models.dart';

import '../../services/download/file_downloader.dart';
import '../../services/download/storage_paths.dart';

/// One reciter's moshaf, as remembered in `meta.json` next to its files so
/// the Downloads screen can name and play it offline.
class RecitationInfo {
  const RecitationInfo({
    required this.reciterId,
    required this.moshafId,
    required this.reciterName,
    required this.moshafName,
    required this.server,
    required this.surahs,
  });

  final int reciterId;
  final int moshafId;
  final String reciterName;
  final String moshafName;
  final String server;

  /// Every surah of this moshaf (name + `NNN.mp3`).
  final List<SurahModel> surahs;

  Map<String, Object?> toJson() => {
    'reciterId': reciterId,
    'moshafId': moshafId,
    'reciterName': reciterName,
    'moshafName': moshafName,
    'server': server,
    'surahs': [
      for (final s in surahs) {'name': s.name, 'url': s.url},
    ],
  };

  static RecitationInfo fromJson(Map<String, dynamic> j) => RecitationInfo(
    reciterId: (j['reciterId'] as num).toInt(),
    moshafId: (j['moshafId'] as num).toInt(),
    reciterName: j['reciterName'] as String? ?? '',
    moshafName: j['moshafName'] as String? ?? '',
    server: j['server'] as String? ?? '',
    surahs: [
      for (final s in (j['surahs'] as List? ?? const []))
        SurahModel(name: s['name'] as String, url: s['url'] as String),
    ],
  );
}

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
      await _writeMetaIfKnown(reciterId, moshafId);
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

  // ── Whole recitation ────────────────────────────────────────────────────

  final Map<String, RecitationInfo> _known = {};
  final Map<String, ({int done, int total})> _bulk = {};
  final Set<String> _bulkCancelled = {};

  String _rk(int reciterId, int moshafId) => '$reciterId/$moshafId';

  Directory _dirOf(int reciterId, int moshafId) =>
      Directory('${AppStorage.audioDir.path}/$reciterId/$moshafId');

  File _metaOf(int reciterId, int moshafId) =>
      File('${_dirOf(reciterId, moshafId).path}/meta.json');

  /// Remembers the names of a recitation the user is looking at, so even a
  /// single downloaded surah shows up named in Downloads.
  void remember(RecitationInfo info) =>
      _known[_rk(info.reciterId, info.moshafId)] = info;

  Future<void> _writeMetaIfKnown(int reciterId, int moshafId) async {
    final info = _known[_rk(reciterId, moshafId)];
    if (info == null) return;
    try {
      await _metaOf(
        reciterId,
        moshafId,
      ).writeAsString(jsonEncode(info.toJson()), flush: true);
    } catch (e) {
      debugPrint('AudioDownload meta write failed: $e');
    }
  }

  /// Done / total while the whole recitation is downloading, else null.
  ({int done, int total})? bulkProgress(int reciterId, int moshafId) =>
      _bulk[_rk(reciterId, moshafId)];

  int downloadedCount(RecitationInfo info) => info.surahs
      .where((s) => isDownloaded(info.reciterId, info.moshafId, s.url))
      .length;

  /// The surahs of [info] stored on the device, in order.
  List<SurahModel> downloadedSurahs(RecitationInfo info) => [
    for (final s in info.surahs)
      if (isDownloaded(info.reciterId, info.moshafId, s.url)) s,
  ];

  int sizeOf(int reciterId, int moshafId) =>
      AppStorage.dirSize(_dirOf(reciterId, moshafId));

  /// Downloads every missing surah of [info], three at a time. Returns true
  /// when all are on the device; a cancelled or failed run resumes later.
  Future<bool> downloadAll(RecitationInfo info) async {
    final k = _rk(info.reciterId, info.moshafId);
    if (_bulk.containsKey(k)) return false;
    remember(info);
    _bulkCancelled.remove(k);
    final pending = [
      for (final s in info.surahs)
        if (!isDownloaded(info.reciterId, info.moshafId, s.url)) s,
    ];
    final total = info.surahs.length;
    var done = total - pending.length;
    _bulk[k] = (done: done, total: total);
    notifyListeners();
    var next = 0;
    var failed = 0;
    Future<void> worker() async {
      while (!_bulkCancelled.contains(k) && next < pending.length) {
        final s = pending[next++];
        final ok = await download(
          reciterId: info.reciterId,
          moshafId: info.moshafId,
          server: info.server,
          fileName: s.url,
        );
        if (ok) {
          done++;
          _bulk[k] = (done: done, total: total);
          notifyListeners();
        } else {
          failed++;
        }
      }
    }

    try {
      await Future.wait([worker(), worker(), worker()]);
      await _writeMetaIfKnown(info.reciterId, info.moshafId);
    } finally {
      _bulk.remove(k);
      _bulkCancelled.remove(k);
      notifyListeners();
    }
    return failed == 0 && done == total;
  }

  void cancelRecitation(int reciterId, int moshafId) {
    final k = _rk(reciterId, moshafId);
    _bulkCancelled.add(k);
    for (final e in _tokens.entries) {
      if (e.key.startsWith('$k/')) e.value.cancel();
    }
  }

  Future<void> deleteRecitation(int reciterId, int moshafId) async {
    cancelRecitation(reciterId, moshafId);
    final dir = _dirOf(reciterId, moshafId);
    if (await dir.exists()) await dir.delete(recursive: true);
    notifyListeners();
  }

  static Map<int, String>? _surahNames;

  static Future<Map<int, String>> _names() async {
    if (_surahNames != null) return _surahNames!;
    final data = json.decode(
      await rootBundle.loadString('assets/json/surah.json'),
    );
    return _surahNames = {
      for (final c in data['chapters'])
        (c['id'] as num).toInt(): c['name_arabic'] as String? ?? '',
    };
  }

  /// Every recitation with at least one surah on the device. Uses its
  /// `meta.json`; older downloads without one get the surah names from the
  /// bundled list and a generic reciter name.
  Future<List<RecitationInfo>> recitations() async {
    final root = AppStorage.audioDir;
    if (!await root.exists()) return const [];
    final out = <RecitationInfo>[];
    for (final r in root.listSync().whereType<Directory>()) {
      final reciterId = int.tryParse(
        r.uri.pathSegments.lastWhere((e) => e.isNotEmpty),
      );
      if (reciterId == null) continue;
      for (final m in r.listSync().whereType<Directory>()) {
        final moshafId = int.tryParse(
          m.uri.pathSegments.lastWhere((e) => e.isNotEmpty),
        );
        if (moshafId == null) continue;
        final files = m
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.mp3'))
            .toList();
        if (files.isEmpty) continue;
        final meta = _metaOf(reciterId, moshafId);
        RecitationInfo? info = _known[_rk(reciterId, moshafId)];
        if (info == null && meta.existsSync()) {
          try {
            info = RecitationInfo.fromJson(
              json.decode(await meta.readAsString()) as Map<String, dynamic>,
            );
          } catch (_) {}
        }
        if (info == null) {
          final names = await _names();
          final urls = files.map((f) => f.uri.pathSegments.last).toList()
            ..sort();
          info = RecitationInfo(
            reciterId: reciterId,
            moshafId: moshafId,
            reciterName: 'قارئ',
            moshafName: '',
            server: '',
            surahs: [
              for (final u in urls)
                SurahModel(
                  name: names[int.tryParse(u.split('.').first) ?? 0] ?? u,
                  url: u,
                ),
            ],
          );
        }
        out.add(info);
      }
    }
    return out;
  }

  Future<void> deleteAll() async {
    for (final t in _tokens.values) {
      t.cancel();
    }
    final dir = AppStorage.audioDir;
    if (await dir.exists()) await dir.delete(recursive: true);
    notifyListeners();
  }
}
