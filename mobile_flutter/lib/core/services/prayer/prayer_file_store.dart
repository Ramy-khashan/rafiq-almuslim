import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'prayer_times_repository.dart';

/// Prayer-times cache kept in one small JSON file (about 60 days, ~10 KB).
///
/// Unlike a Hive box this has no open handle or lock, so the app isolate and
/// the WorkManager isolate can both use it safely: writes are atomic
/// (temp file + rename) and every read first checks the file's mtime so one
/// isolate sees what the other wrote.
class FilePrayerStore extends PrayerStore {
  FilePrayerStore._(this._file);

  final File _file;
  Map<String, Map<String, dynamic>> _m = {};
  String? _loadedStamp;
  DateTime _lastCheck = DateTime.fromMillisecondsSinceEpoch(0);

  static Future<FilePrayerStore> open({File? file}) async {
    file ??= File(
      '${(await getApplicationSupportDirectory()).path}/prayer_times_v1.json',
    );
    final s = FilePrayerStore._(file);
    s._load();
    return s;
  }

  /// Change detector: mtime alone can tie within the clock's resolution.
  String _stamp() =>
      '${_file.lastModifiedSync().microsecondsSinceEpoch}:${_file.lengthSync()}';

  void _load() {
    try {
      if (!_file.existsSync()) return;
      final raw = jsonDecode(_file.readAsStringSync());
      final next = <String, Map<String, dynamic>>{};
      if (raw is Map) {
        for (final e in raw.entries) {
          final v = e.value;
          if (e.key is String && v is Map) {
            next[e.key as String] = Map<String, dynamic>.from(v);
          }
        }
      }
      _m = next;
      _loadedStamp = _stamp();
    } catch (e) {
      // Corrupt/partial file: treat as empty, the next refresh rewrites it.
      debugPrint('FilePrayerStore: load failed: $e');
      _m = {};
    }
  }

  void _sync({bool force = false}) {
    final now = DateTime.now();
    if (!force && now.difference(_lastCheck) < const Duration(seconds: 1)) {
      return;
    }
    _lastCheck = now;
    try {
      if (_file.existsSync() && _stamp() != _loadedStamp) {
        _load();
      }
    } catch (_) {}
  }

  Future<void> _flush() async {
    final tmp = File(
      '${_file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    try {
      await tmp.writeAsString(jsonEncode(_m), flush: true);
      await tmp.rename(_file.path);
      _loadedStamp = _stamp();
    } catch (e) {
      debugPrint('FilePrayerStore: flush failed: $e');
      try {
        if (tmp.existsSync()) tmp.deleteSync();
      } catch (_) {}
    }
  }

  @override
  Map<String, dynamic>? read(String key) {
    _sync();
    return _m[key];
  }

  @override
  Iterable<String> get keys {
    _sync();
    return _m.keys;
  }

  @override
  Future<void> write(String key, Map<String, dynamic> value) =>
      writeAll({key: value});

  @override
  Future<void> writeAll(Map<String, Map<String, dynamic>> entries) async {
    _sync(force: true);
    _m.addAll(entries);
    await _flush();
  }

  @override
  Future<void> delete(String key) => deleteAll([key]);

  @override
  Future<void> deleteAll(Iterable<String> keys) async {
    _sync(force: true);
    for (final k in keys) {
      _m.remove(k);
    }
    await _flush();
  }

  @override
  Future<void> clear() async {
    _m = {};
    await _flush();
  }
}
