import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../connection/concept/exceptions.dart';
import '../../models/download_models.dart';
import '../../models/hadith_models.dart';
import '../../utils/functions/arabic_search.dart';
import '../../utils/functions/hive_init.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import '../hadiths_details/hadiths_details_repository_impl.dart';

/// Cache-first access to hadith pages. Every page that is fetched (either
/// while reading or through [downloadBook]) is stored in a per-book Hive box
/// (`hadith_<slug>`), keyed by page number.
class HadithCacheRepository {
  final HadithsDetailsRepositoryImpl remote;
  HadithCacheRepository({required this.remote});

  static const int pageSize = 50;
  static const String _metaKey = 'meta';

  final Map<String, ValueNotifier<PackProgress>> _progress = {};
  final Set<String> _cancelled = {};

  String _boxName(String slug) => 'hadith_${slug.replaceAll('-', '_')}';
  String _doneKey(String slug) => 'hadith_done_$slug';

  bool isDownloaded(String slug) => PreferenceUtils.getBool(_doneKey(slug));

  ValueNotifier<PackProgress> progressFor(String slug) => _progress.putIfAbsent(
    slug,
    () => ValueNotifier(
      isDownloaded(slug) ? const PackProgress.done() : const PackProgress(),
    ),
  );

  Future<Box> _box(String slug) => HiveInit.openBox(_boxName(slug));

  /// Returns the requested page from the cache, falling back to the network
  /// (and caching the result).
  Future<Either<ServerException, HadithPage>> getPage(
    String slug,
    int page,
  ) async {
    try {
      final box = await _box(slug);
      final cached = _readPage(box, page);
      if (cached != null) return right(cached);
    } catch (e) {
      debugPrint('HadithCache read failed: $e');
    }
    final res = await remote.hadithsPage(
      name: slug,
      page: page,
      limit: pageSize,
    );
    await res.fold((_) async {}, (p) async {
      try {
        await _store(await _box(slug), page, p);
      } catch (e) {
        debugPrint('HadithCache write failed: $e');
      }
    });
    return res;
  }

  HadithPage? _readPage(Box box, int page) {
    final raw = box.get(page);
    final meta = box.get(_metaKey);
    if (raw is! List || meta is! Map) return null;
    final items = <HadithsDetailsModel>[];
    for (final e in raw) {
      if (e is! Map) return null;
      items.add(
        HadithsDetailsModel(
          number: (e['n'] as num?)?.toInt(),
          arab: e['a'] as String?,
        ),
      );
    }
    return HadithPage(items, (meta['totalPages'] as num?)?.toInt() ?? page);
  }

  Future<void> _store(Box box, int page, HadithPage p) async {
    await box.put(page, [
      for (final h in p.items) {'n': h.number, 'a': h.arab},
    ]);
    await box.put(_metaKey, {'totalPages': p.totalPages});
  }

  /// Downloads every page of a book. Already cached pages are skipped, so a
  /// cancelled or failed run resumes where it stopped.
  Future<void> downloadBook(String slug) async {
    final notifier = progressFor(slug);
    if (notifier.value.isRunning) return;
    _cancelled.remove(slug);
    notifier.value = const PackProgress(status: PackStatus.running);
    try {
      final box = await _box(slug);
      var total = 0;
      final meta = box.get(_metaKey);
      if (meta is Map) total = (meta['totalPages'] as num?)?.toInt() ?? 0;
      var page = 1;
      var done = 0;
      while (total == 0 || page <= total) {
        if (_cancelled.contains(slug)) throw const DownloadCancelled();
        if (_readPage(box, page) == null) {
          Either<ServerException, HadithPage>? res;
          for (var attempt = 0; attempt < 3; attempt++) {
            res = await remote.hadithsPage(
              name: slug,
              page: page,
              limit: pageSize,
            );
            if (res.isRight()) break;
            if (_cancelled.contains(slug)) throw const DownloadCancelled();
            await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
          }
          final failure = res!.fold<ServerException?>((l) => l, (_) => null);
          if (failure != null) throw failure;
          final p = res.getOrElse(() => const HadithPage([], 0));
          total = p.totalPages;
          await _store(box, page, p);
        }
        done = page;
        page++;
        notifier.value = PackProgress(
          status: PackStatus.running,
          done: done,
          total: total,
        );
      }
      await PreferenceUtils.setBool(_doneKey(slug), true);
      notifier.value = PackProgress.done(total);
    } on DownloadCancelled {
      notifier.value = const PackProgress();
    } catch (e) {
      notifier.value = PackProgress(
        status: PackStatus.error,
        done: notifier.value.done,
        total: notifier.value.total,
        message: e is NoInternetConnectionException
            ? 'لا يوجد اتصال بالإنترنت'
            : 'تعذّر إكمال التحميل',
      );
    }
  }

  void cancel(String slug) => _cancelled.add(slug);

  /// Searches the cached pages of [slugs] (whole downloaded books, and the
  /// pages read so far of the others). Yields the hits found so far after
  /// every page, so results appear while the search runs; stops at [limit]
  /// or when [cancelled] returns true.
  Stream<List<HadithSearchHit>> search(
    ArabicSearch query, {
    required List<String> slugs,
    bool Function()? cancelled,
    int limit = 300,
  }) async* {
    final hits = <HadithSearchHit>[];
    if (query.isEmpty) {
      yield hits;
      return;
    }
    for (final slug in slugs) {
      final Box box;
      try {
        box = await _box(slug);
      } catch (_) {
        continue;
      }
      final pages = box.keys.whereType<int>().toList()..sort();
      for (final page in pages) {
        if (cancelled?.call() ?? false) return;
        final raw = box.get(page);
        if (raw is! List) continue;
        for (final e in raw) {
          if (e is! Map) continue;
          final text = e['a'];
          if (text is! String || !query.matches(text)) continue;
          hits.add(
            HadithSearchHit(
              slug: slug,
              number: (e['n'] as num?)?.toInt(),
              text: text,
            ),
          );
          if (hits.length >= limit) {
            yield List.of(hits);
            return;
          }
        }
        yield List.of(hits);
        await Future<void>.delayed(Duration.zero); // keep the UI responsive
      }
    }
    yield List.of(hits);
  }

  /// Number of pages stored for [slug] (to tell how much a search covers).
  Future<int> cachedPages(String slug) async {
    try {
      return (await _box(slug)).keys.whereType<int>().length;
    } catch (_) {
      return 0;
    }
  }

  Future<void> deleteBook(String slug) async {
    cancel(slug);
    final name = _boxName(slug);
    if (Hive.isBoxOpen(name)) await Hive.box(name).deleteFromDisk();
    await Hive.deleteBoxFromDisk(name);
    await PreferenceUtils.setBool(_doneKey(slug), false);
    progressFor(slug).value = const PackProgress();
  }

  /// Size of the book's box file in bytes (0 when it has not been created).
  Future<int> sizeBytes(String slug) async {
    try {
      final box = await _box(slug);
      final path = box.path;
      if (path == null) return 0;
      final f = File(path);
      return await f.exists() ? await f.length() : 0;
    } catch (_) {
      return 0;
    }
  }
}

/// One hadith found by [HadithCacheRepository.search].
class HadithSearchHit {
  const HadithSearchHit({required this.slug, this.number, required this.text});

  final String slug;
  final int? number;
  final String text;
}
