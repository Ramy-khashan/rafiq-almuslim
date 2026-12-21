import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../connection/concept/end_points.dart';
import '../../models/download_models.dart';
import '../../services/download/file_downloader.dart';
import '../../utils/functions/hive_init.dart';
import '../../utils/functions/shared_preferance_utils.dart';

/// Cache-first tafsir text per ayah. Each book has its Hive box
/// (`tafsir_<id>`) keyed `surah:ayah`; an ayah is cached the first time it is
/// read, and [downloadBook] fills the whole box from Quranpedia's dump.
///
/// Values are the source's light HTML (see `parseTafsirHtml`); an empty
/// string means the book has nothing for that ayah.
class TafsirRepository {
  TafsirRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 40),
            ),
          );

  final Dio _dio;
  final Map<int, ValueNotifier<PackProgress>> _progress = {};
  final Map<int, CancelToken> _cancels = {};

  String _boxName(int book) => 'tafsir_$book';
  String _doneKey(int book) => 'tafsir_done_$book';
  static String _key(int surah, int ayah) => '$surah:$ayah';

  Future<Box> _box(int book) => HiveInit.openBox(_boxName(book));

  bool isDownloaded(int book) => PreferenceUtils.getBool(_doneKey(book));

  ValueNotifier<PackProgress> progressFor(int book) => _progress.putIfAbsent(
    book,
    () => ValueNotifier(
      isDownloaded(book) ? const PackProgress.done() : const PackProgress(),
    ),
  );

  /// The tafsir of one ayah: cache first, then the network.
  Future<String> ayah(int book, int surah, int ayah) async {
    final box = await _box(book);
    final cached = box.get(_key(surah, ayah));
    if (cached is String) return cached;
    // A downloaded book has every ayah it explains; the rest are covered
    // together with a neighbouring ayah.
    if (isDownloaded(book)) return '';
    final res = await _dio.get<Map<String, dynamic>>(
      EndPoints.tafsirAyah(book, surah, ayah),
    );
    final text = _contentText(res.data?['content']);
    await box.put(_key(surah, ayah), text);
    return text;
  }

  /// Downloads the whole book (one gzip file) for reading offline.
  Future<void> downloadBook(int book) async {
    final notifier = progressFor(book);
    if (notifier.value.isRunning) return;
    final cancel = _cancels[book] = CancelToken();
    notifier.value = const PackProgress(status: PackStatus.running);
    final tmp = File(
      '${(await Directory.systemTemp.createTemp('tafsir')).path}/$book.json.gz',
    );
    try {
      await FileDownloader.download(
        EndPoints.tafsirBook(book),
        tmp,
        cancelToken: cancel,
        onProgress: (r, t) => notifier.value = PackProgress(
          status: PackStatus.running,
          done: r,
          total: t,
        ),
      );
      final entries = await compute(parseTafsirDump, await tmp.readAsBytes());
      final box = await _box(book);
      await box.putAll(entries);
      await PreferenceUtils.setBool(_doneKey(book), true);
      notifier.value = const PackProgress.done();
    } catch (e) {
      if (cancel.isCancelled) {
        notifier.value = const PackProgress();
      } else {
        debugPrint('Tafsir $book download failed: $e');
        notifier.value = const PackProgress(
          status: PackStatus.error,
          message: 'تعذّر التحميل، حاول مرة أخرى',
        );
      }
    } finally {
      _cancels.remove(book);
      try {
        await tmp.parent.delete(recursive: true);
      } catch (_) {}
    }
  }

  /// Every cached ayah of [book]; complete after [downloadBook]. Throws when
  /// the book is not downloaded.
  Future<Map<String, String>> allOf(int book) async {
    if (!isDownloaded(book)) throw StateError('tafsir $book not downloaded');
    final box = await _box(book);
    return {
      for (final k in box.keys)
        if (box.get(k) case final String v) k.toString(): v,
    };
  }

  void cancel(int book) => _cancels[book]?.cancel();

  Future<void> delete(int book) async {
    await PreferenceUtils.setBool(_doneKey(book), false);
    try {
      await (await _box(book)).clear();
    } catch (_) {}
    progressFor(book).value = const PackProgress();
  }

  static String _contentText(dynamic content) {
    if (content is! List) return '';
    return content
        .whereType<Map>()
        .map((c) => (c['text'] ?? '').toString().trim())
        .where((t) => t.isNotEmpty)
        .join('<br /><br />');
  }

  /// `{surah:ayah: text}` from a Quranpedia `tafsir-book-<id>.json.gz` file.
  /// Top level so it can run in an isolate.
  static Map<String, String> parseTafsirDump(List<int> gz) {
    final json = jsonDecode(utf8.decode(gzip.decode(gz)));
    final out = <String, String>{};
    for (final a in (json['ayahs'] as List)) {
      if (a is! Map) continue;
      final s = (a['surah'] as num?)?.toInt();
      final n = (a['ayah'] as num?)?.toInt();
      if (s == null || n == null) continue;
      out[_key(s, n)] = _contentText(a['content']);
    }
    return out;
  }
}
