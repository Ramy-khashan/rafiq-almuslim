import 'dart:async' show Future;

import 'package:shared_preferences/shared_preferences.dart';

/// A type-safe, synchronous-read wrapper around [SharedPreferences].
/// Call [init] once before any read operations (e.g., in main()). Reads before
/// [init] (or a platform failure) return the default instead of throwing.
class PreferenceUtils {
  static Future<SharedPreferences> get _instance async =>
      _prefsInstance ??= await SharedPreferences.getInstance();
  static SharedPreferences? _prefsInstance;

  static Future<SharedPreferences> init() async {
    _prefsInstance = await _instance;
    return _prefsInstance!;
  }

  /// Re-reads values from disk. Needed in background isolates / after another
  /// isolate wrote to the same preferences file.
  static Future<void> reload() async => (await _instance).reload();

  // ── String ────────────────────────────────────────────────────────────────
  static String getString(String key, [String? defValue]) =>
      _prefsInstance?.getString(key) ?? defValue ?? '';

  static Future<void> setString(String key, String value) async =>
      (await _instance).setString(key, value);

  // ── Bool ──────────────────────────────────────────────────────────────────
  static bool getBool(String key, [bool defValue = false]) =>
      _prefsInstance?.getBool(key) ?? defValue;

  static Future<void> setBool(String key, bool value) async =>
      (await _instance).setBool(key, value);

  // ── Int ───────────────────────────────────────────────────────────────────
  static int getInt(String key, [int defValue = 0]) =>
      _prefsInstance?.getInt(key) ?? defValue;

  static Future<void> setInt(String key, int value) async =>
      (await _instance).setInt(key, value);

  // ── Double ────────────────────────────────────────────────────────────────
  static double getDouble(String key, [double defValue = 0.0]) =>
      _prefsInstance?.getDouble(key) ?? defValue;

  static Future<void> setDouble(String key, double value) async =>
      (await _instance).setDouble(key, value);

  // ── StringList ────────────────────────────────────────────────────────────
  static List<String> getStringList(
    String key, [
    List<String> defValue = const [],
  ]) => _prefsInstance?.getStringList(key) ?? defValue;

  static Future<void> setStringList(String key, List<String> value) async =>
      (await _instance).setStringList(key, value);

  // ── Utilities ─────────────────────────────────────────────────────────────
  static bool containsKey(String key) =>
      (_prefsInstance?.containsKey(key) ?? false);

  static Future<void> remove(String key) async => (await _instance).remove(key);

  static Future<void> clear() async => (await _instance).clear();

  /// Returns all stored key-value pairs as a read-only map.
  static Map<String, Object?> getAll() {
    final p = _prefsInstance;
    if (p == null) return const {};
    return {for (final k in p.getKeys()) k: p.get(k)};
  }
}
