import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../connection/concept/exceptions.dart';
import '../../data/morning_evening_azkar.dart';
import '../../models/azkar_models.dart';
import '../../models/download_models.dart';
import '../../models/quran_models.dart';
import '../../repository/azkar/azkar_repository_impl.dart';
import '../../repository/quran_head_line/quran_impl.dart';
import '../../utils/constant/app_string.dart';
import '../../utils/constant/storage_key.dart';
import '../../utils/functions/hive_init.dart';
import '../../utils/functions/service_locator.dart';
import '../../utils/functions/shared_preferance_utils.dart';

/// Offline-first access to the text content packs (Quran text and Azkar).
///
/// Screens call [getAzkar] / [getQuranSurah]: they return cached Hive data
/// when available, otherwise download the pack, store it and return.
///
/// [startBackgroundCache] downloads both packs in the background (called
/// after onboarding and from the Downloads screen) and reports progress via
/// [quranProgress] / [azkarProgress]. Packs resume: azkar categories already
/// stored are skipped, and a completion flag is kept in prefs per pack.
class DataInitService {
  DataInitService._();
  static final DataInitService instance = DataInitService._();

  static const int _kAzkarCount = 132;
  static const int _kQuranCount = 114;
  static const int _kMaxRetries = 2;
  static const int _kAzkarConcurrency = 6;

  /// Quran pack steps: 3 editions fetched + 1 store step.
  static const int _kQuranSteps = 4;

  final ValueNotifier<PackProgress> quranProgress = ValueNotifier(
    const PackProgress(),
  );
  final ValueNotifier<PackProgress> azkarProgress = ValueNotifier(
    const PackProgress(),
  );

  Future<void>? _quranFuture;
  Future<void>? _azkarFuture;

  QuranImpl get _quranRepo => sl<QuranImpl>();
  AzkarRepositoryImpl get _azkarRepo => sl<AzkarRepositoryImpl>();

  Box get _azkarBox => Hive.box(AppString.azkarHiveBox);
  LazyBox get _quranBox => Hive.lazyBox(AppString.quranHiveBox);

  bool get isQuranReady =>
      PreferenceUtils.getBool(StorageKey.quranDataReady) &&
      _quranBox.length >= _kQuranCount;
  bool get isAzkarReady => PreferenceUtils.getBool(StorageKey.azkarDataReady);

  /// Sets the initial progress values from what is already stored.
  void refreshStatus() {
    if (!quranProgress.value.isRunning) {
      quranProgress.value = isQuranReady
          ? const PackProgress.done()
          : const PackProgress();
    }
    if (!azkarProgress.value.isRunning) {
      azkarProgress.value = isAzkarReady
          ? const PackProgress.done()
          : PackProgress(done: _azkarBox.length, total: _kAzkarCount);
    }
  }

  // ── On-demand getters (used by screens) ───────────────────────────────────

  /// Returns azkar for category [id] (1-based).
  Future<List<AzkarModel>> getAzkar(int id) async {
    final source = MorningEveningAzkar.sourceOf(id);
    final key = source - 1;
    final cached = HiveInit.readList<AzkarModel>(_azkarBox, key);
    if (cached != null && cached.isNotEmpty) {
      return MorningEveningAzkar.view(id, cached);
    }

    final list = await _fetchAzkarCategory(source);
    if (list.isNotEmpty) await _azkarBox.put(key, list);
    return MorningEveningAzkar.view(id, list);
  }

  /// Returns ayahs for surah [surahNumber] (1-based). When the Quran pack is
  /// not stored yet it is downloaded first (3 requests for the whole Quran).
  Future<List<QuranModel>> getQuranSurah(int surahNumber) async {
    final key = surahNumber - 1;
    Future<List<QuranModel>?> read() async {
      try {
        return HiveInit.castList<QuranModel>(await _quranBox.get(key));
      } catch (e) {
        debugPrint('getQuranSurah($surahNumber) read failed: $e');
        return null;
      }
    }

    final cached = await read();
    if (cached != null && cached.isNotEmpty) return cached;

    await downloadQuranPack();
    return await read() ?? [];
  }

  // ── Packs ─────────────────────────────────────────────────────────────────

  /// Starts both text packs in the background. Safe to call repeatedly.
  void startBackgroundCache() {
    unawaited(downloadQuranPack());
    unawaited(downloadAzkarPack());
  }

  Future<void> downloadQuranPack() {
    if (isQuranReady) {
      quranProgress.value = const PackProgress.done();
      return Future.value();
    }
    return _quranFuture ??= _runQuranPack().whenComplete(() {
      _quranFuture = null;
    });
  }

  Future<void> downloadAzkarPack() {
    if (isAzkarReady) {
      azkarProgress.value = const PackProgress.done();
      return Future.value();
    }
    return _azkarFuture ??= _runAzkarPack().whenComplete(() {
      _azkarFuture = null;
    });
  }

  Future<void> _runQuranPack() async {
    quranProgress.value = const PackProgress(
      status: PackStatus.running,
      total: _kQuranSteps,
    );
    Object? lastError;
    for (var attempt = 0; attempt <= _kMaxRetries; attempt++) {
      try {
        final data = await _quranRepo.fetchWholeQuran(
          onStep: (s) => quranProgress.value = PackProgress(
            status: PackStatus.running,
            done: s,
            total: _kQuranSteps,
          ),
        );
        // One surah at a time, yielding between writes, so encoding the pack
        // never blocks the UI thread for long.
        for (final e in data.entries) {
          await _quranBox.put(e.key - 1, e.value);
          await Future<void>.delayed(Duration.zero);
        }
        await PreferenceUtils.setBool(StorageKey.quranDataReady, true);
        quranProgress.value = const PackProgress.done();
        return;
      } catch (e) {
        lastError = e;
        debugPrint('Quran pack attempt ${attempt + 1} failed: $e');
        if (attempt < _kMaxRetries) {
          await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
        }
      }
    }
    quranProgress.value = PackProgress(
      status: PackStatus.error,
      total: _kQuranSteps,
      message: _messageFor(lastError),
    );
  }

  Future<List<AzkarModel>> _fetchAzkarCategory(int id) async {
    for (var retry = 0; retry <= _kMaxRetries; retry++) {
      final result = await _azkarRepo.azkarBilingual(id);
      final list = result.fold((_) => <AzkarModel>[], (data) => data);
      if (list.isNotEmpty) return list;
      if (retry < _kMaxRetries) {
        await Future.delayed(Duration(milliseconds: 300 * (retry + 1)));
      }
    }
    return [];
  }

  Future<void> _runAzkarPack() async {
    final box = _azkarBox;
    final pending = [
      for (var i = 1; i <= _kAzkarCount; i++)
        if (!box.containsKey(i - 1)) i,
    ];
    var done = _kAzkarCount - pending.length;
    azkarProgress.value = PackProgress(
      status: PackStatus.running,
      done: done,
      total: _kAzkarCount,
    );

    var next = 0;
    Future<void> worker() async {
      while (true) {
        if (next >= pending.length) return;
        final id = pending[next++];
        final list = await _fetchAzkarCategory(id);
        if (list.isNotEmpty) {
          await box.put(id - 1, list);
          done++;
          azkarProgress.value = PackProgress(
            status: PackStatus.running,
            done: done,
            total: _kAzkarCount,
          );
        }
      }
    }

    await Future.wait(List.generate(_kAzkarConcurrency, (_) => worker()));

    if (box.length >= _kAzkarCount) {
      await PreferenceUtils.setBool(StorageKey.azkarDataReady, true);
      azkarProgress.value = const PackProgress.done();
    } else {
      azkarProgress.value = PackProgress(
        status: PackStatus.error,
        done: box.length,
        total: _kAzkarCount,
        message: 'تعذّر تحميل بعض الأذكار، حاول مرة أخرى',
      );
    }
  }

  Future<void> deleteQuranPack() async {
    await _quranBox.clear();
    await PreferenceUtils.setBool(StorageKey.quranDataReady, false);
    quranProgress.value = const PackProgress();
  }

  Future<void> deleteAzkarPack() async {
    await _azkarBox.clear();
    await PreferenceUtils.setBool(StorageKey.azkarDataReady, false);
    azkarProgress.value = const PackProgress();
  }

  int boxSize(String name) {
    String? p;
    try {
      if (Hive.isBoxOpen(name)) {
        p = name == AppString.quranHiveBox
            ? Hive.lazyBox(name).path
            : Hive.box(name).path;
      }
    } catch (_) {}
    return p == null ? 0 : _lengthOrZero(p);
  }

  String _messageFor(Object? e) => e is NoInternetConnectionException
      ? 'لا يوجد اتصال بالإنترنت'
      : 'تعذّر إكمال التحميل';
}

int _lengthOrZero(String path) {
  try {
    return File(path).lengthSync();
  } catch (_) {
    return 0;
  }
}
