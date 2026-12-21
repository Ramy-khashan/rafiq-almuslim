import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../models/azkar_models.dart';
import '../../models/quran_models.dart';
import '../constant/app_string.dart';
import '../constant/storage_key.dart';
import 'shared_preferance_utils.dart';

/// Single place that initialises Hive, registers adapters and opens the
/// app boxes. Safe to call repeatedly and from a background isolate (each
/// isolate has its own Hive instance, so each must call [ensureInitialized]).
///
/// All boxes are opened **untyped**: Hive returns `List<dynamic>` for stored
/// lists, so a `Box<List<T>>` cast would throw after a restart. Read lists
/// with [readList].
class HiveInit {
  HiveInit._();

  /// Bump when the shape of cached content changes; boxes are cleared once.
  static const int contentVersion = 3;

  static bool _ready = false;

  /// Hive init + adapters only (no boxes). Cheap enough for the WorkManager
  /// background isolate, which must not open the large Quran box.
  static Future<void> initCore() async {
    if (_ready) return;
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(AzkarModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(QuranModelAdapter());
    _ready = true;
  }

  static Future<void> ensureInitialized() async {
    await initCore();
    await openBox(AppString.azkarHiveBox);
    // The Quran pack is large: a lazy box reads one surah at a time instead
    // of decoding every ayah into memory at startup.
    await openLazyBox(AppString.quranHiveBox);
  }

  /// Like [openBox] but values are read from disk on demand.
  static Future<LazyBox> openLazyBox(String name) async {
    if (Hive.isBoxOpen(name)) return Hive.lazyBox(name);
    try {
      return await Hive.openLazyBox(name);
    } catch (e) {
      debugPrint('HiveInit.openLazyBox($name) failed: $e — recreating');
      await Hive.deleteBoxFromDisk(name);
      return Hive.openLazyBox(name);
    }
  }

  /// Opens (or returns the already open) untyped box. If the file on disk is
  /// corrupt or incompatible it is deleted and recreated empty.
  static Future<Box> openBox(String name) async {
    if (Hive.isBoxOpen(name)) return Hive.box(name);
    try {
      return await Hive.openBox(name);
    } catch (e) {
      debugPrint('HiveInit.openBox($name) failed: $e — recreating');
      await Hive.deleteBoxFromDisk(name);
      return Hive.openBox(name);
    }
  }

  /// Clears content cached by older builds exactly once: v2 changed the
  /// Quran/Azkar sources and language, v3 the Quran pack's tafsir (المنتخب).
  /// Requires [PreferenceUtils.init] to have run.
  static Future<void> migrateIfNeeded() async {
    final from = PreferenceUtils.getInt(StorageKey.contentVersion);
    if (from >= contentVersion) return;
    if (from < 2) {
      await Hive.box(AppString.azkarHiveBox).clear();
      await PreferenceUtils.setBool(StorageKey.azkarDataReady, false);
    }
    await Hive.lazyBox(AppString.quranHiveBox).clear();
    await PreferenceUtils.setBool(StorageKey.quranDataReady, false);
    await PreferenceUtils.setInt(StorageKey.contentVersion, contentVersion);
  }

  /// Reads a list stored under [key]; returns null when absent or when the
  /// stored contents are not all of type [T].
  static List<T>? readList<T>(Box box, dynamic key) =>
      castList<T>(box.get(key));

  /// Same as [readList] for an already-read value (e.g. from a [LazyBox]).
  static List<T>? castList<T>(dynamic v) {
    if (v is! List) return null;
    final out = v.whereType<T>().toList();
    return out.length == v.length ? out : null;
  }
}

/// Async counterpart of [HiveInit.readList] for a [LazyBox].
Future<List<T>?> readListLazy<T>(LazyBox box, dynamic key) async {
  final v = await box.get(key);
  if (v is! List) return null;
  final out = v.whereType<T>().toList();
  return out.length == v.length ? out : null;
}
