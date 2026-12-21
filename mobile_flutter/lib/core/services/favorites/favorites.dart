import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';

/// What a favorite is.
enum FavoriteKind {
  ayah('آيات'),
  surah('سور'),
  hadith('أحاديث'),
  zikr('أذكار'),
  tafsir('تفاسير');

  const FavoriteKind(this.label);
  final String label;
}

/// A saved item. It keeps its own text, so the favorites list shows it
/// without loading anything; [surah] / [ayah] / [bookId] let it be opened.
class Favorite {
  const Favorite({
    required this.kind,
    required this.key,
    required this.title,
    required this.text,
    this.surah = 0,
    this.ayah = 0,
    this.bookId = 0,
    this.savedAt = 0,
  });

  final FavoriteKind kind;

  /// Unique within [kind] (e.g. "2:255", "bukhari:1", "27:93").
  final String key;

  /// Where it is from: "سورة البقرة - آية ٢٥٥", the book, the azkar title.
  final String title;
  final String text;

  /// 1-based; 0 when not about an ayah / surah.
  final int surah;
  final int ayah;
  final int bookId;

  /// Milliseconds since epoch.
  final int savedAt;

  String get id => '${kind.name}|$key';

  Map<String, Object> toJson() => {
    'k': kind.name,
    'key': key,
    'title': title,
    'text': text,
    's': surah,
    'a': ayah,
    'b': bookId,
    't': savedAt,
  };

  static Favorite? fromJson(Object? j) {
    if (j is! Map) return null;
    final kind = FavoriteKind.values.asNameMap()[j['k']];
    if (kind == null || j['key'] is! String) return null;
    int n(String k) => j[k] is int ? j[k] as int : 0;
    return Favorite(
      kind: kind,
      key: j['key'] as String,
      title: (j['title'] as String?) ?? '',
      text: (j['text'] as String?) ?? '',
      surah: n('s'),
      ayah: n('a'),
      bookId: n('b'),
      savedAt: n('t'),
    );
  }
}

/// The user's favorites, newest first, kept in prefs as one JSON list.
class Favorites {
  Favorites._();

  /// Bumped on every change; the hearts and the favorites screen listen.
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static List<Favorite>? _cache;

  static List<Favorite> get all => List.unmodifiable(_cache ??= _load());

  static List<Favorite> _load() {
    try {
      final raw = PreferenceUtils.getString(StorageKey.favorites);
      if (raw.isEmpty) return [];
      return [
        for (final j in jsonDecode(raw) as List) ?Favorite.fromJson(j),
      ];
    } catch (_) {
      return [];
    }
  }

  static bool contains(FavoriteKind kind, String key) =>
      (_cache ??= _load()).any((f) => f.kind == kind && f.key == key);

  /// Adds [f] (stamped now) or removes it if already saved. Returns whether
  /// it is saved afterwards.
  static Future<bool> toggle(Favorite f) async {
    final list = _cache ??= _load();
    final i = list.indexWhere((e) => e.id == f.id);
    final added = i < 0;
    if (added) {
      list.insert(
        0,
        Favorite(
          kind: f.kind,
          key: f.key,
          title: f.title,
          text: f.text,
          surah: f.surah,
          ayah: f.ayah,
          bookId: f.bookId,
          savedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } else {
      list.removeAt(i);
    }
    await _save(list);
    return added;
  }

  static Future<void> remove(Favorite f) async {
    final list = _cache ??= _load();
    list.removeWhere((e) => e.id == f.id);
    await _save(list);
  }

  static Future<void> _save(List<Favorite> list) async {
    await PreferenceUtils.setString(
      StorageKey.favorites,
      jsonEncode([for (final f in list) f.toJson()]),
    );
    revision.value++;
  }

  /// Forgets the in-memory copy (tests, data reset).
  @visibleForTesting
  static void reset() => _cache = null;
}
