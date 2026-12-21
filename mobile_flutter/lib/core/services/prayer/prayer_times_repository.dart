// ignore_for_file: prefer_initializing_formals

import 'dart:convert';

import 'package:adhan_dart/adhan_dart.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../connection/concept/end_points.dart';
import '../../connection/implementation/dio_consumer.dart';
import '../../connection/interfaces/api_consumer.dart';
import 'prayer_file_store.dart';
import 'prayer_method.dart';

/// The five daily prayers, in order. The index is used in notification IDs.
enum PrayerKind { fajr, dhuhr, asr, maghrib, isha }

/// Where a [DayPrayerTimes] came from.
enum PrayerSource {
  /// Cached from the Aladhan API for exactly this day.
  cache,

  /// This day was not cached; the most recent cached day was reused.
  fallbackCache,

  /// Nothing cached: computed on-device with `adhan_dart`.
  computed,
}

/// Prayer times of one calendar day, as local [DateTime]s.
class DayPrayerTimes {
  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final PrayerSource source;

  const DayPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.source,
  });

  DateTime timeFor(PrayerKind k) => switch (k) {
    PrayerKind.fajr => fajr,
    PrayerKind.dhuhr => dhuhr,
    PrayerKind.asr => asr,
    PrayerKind.maghrib => maghrib,
    PrayerKind.isha => isha,
  };

  List<DateTime> get five => [fajr, dhuhr, asr, maghrib, isha];
}

/// Minimal key/value storage so the repository is testable without disk.
abstract class PrayerStore {
  Map<String, dynamic>? read(String key);
  Future<void> write(String key, Map<String, dynamic> value);
  Future<void> delete(String key);
  Iterable<String> get keys;
  Future<void> clear();

  /// Batch variants: one disk write instead of one per day.
  Future<void> writeAll(Map<String, Map<String, dynamic>> entries) async {
    for (final e in entries.entries) {
      await write(e.key, e.value);
    }
  }

  Future<void> deleteAll(Iterable<String> keys) async {
    for (final k in keys.toList()) {
      await delete(k);
    }
  }
}

class MemoryPrayerStore extends PrayerStore {
  final Map<String, Map<String, dynamic>> _m = {};
  @override
  Map<String, dynamic>? read(String key) => _m[key];
  @override
  Future<void> write(String key, Map<String, dynamic> value) async =>
      _m[key] = value;
  @override
  Future<void> delete(String key) async => _m.remove(key);
  @override
  Iterable<String> get keys => _m.keys;
  @override
  Future<void> clear() async => _m.clear();
}

/// Prayer times: Aladhan calendar API -> file cache keyed by `yyyy-MM-dd`
/// -> offline fallback to the most recent cached day -> on-device compute.
class PrayerTimesRepository {
  static const String metaKey = 'meta';

  /// Cached entries are only reused when their coordinates are this close
  /// (in degrees, ~25 km) to the requested ones.
  static const double locationTolerance = 0.25;

  final ApiConsumer _api;
  final PrayerStore _store;
  final DateTime Function() _now;

  PrayerTimesRepository({
    required ApiConsumer api,
    required PrayerStore store,
    DateTime Function()? now,
  }) : _api = api,
       _store = store,
       _now = now ?? DateTime.now;

  static PrayerTimesRepository? _instance;

  /// The repository if [instance] already ran in this isolate.
  static PrayerTimesRepository? get instanceOrNull => _instance;

  /// Process-wide repository backed by a JSON file (safe to use from both
  /// the app isolate and the WorkManager isolate). Falls back to memory when
  /// the file cannot be opened. Reuses the shared Dio when registered.
  static Future<PrayerTimesRepository> instance() async {
    if (_instance != null) return _instance!;
    PrayerStore store;
    try {
      store = await FilePrayerStore.open();
    } catch (e) {
      debugPrint(
        'PrayerTimesRepository: file store unavailable ($e), memory only',
      );
      store = MemoryPrayerStore();
    }
    final ApiConsumer api = GetIt.I.isRegistered<ApiConsumer>()
        ? GetIt.I<ApiConsumer>()
        : DioConsumer(client: Dio());
    return _instance ??= PrayerTimesRepository(api: api, store: store);
  }

  static String keyFor(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  // ── Fetch ─────────────────────────────────────────────────────────────────

  /// Fetches the current and next month from Aladhan and caches them.
  /// Never throws. Returns true when at least the current month was stored.
  Future<bool> refresh({
    required double latitude,
    required double longitude,
    required int method,
  }) async {
    method = PrayerMethod.resolve(method, latitude, longitude).id;
    final now = _now();
    final months = <DateTime>[
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1),
    ];
    var currentOk = false;
    for (var i = 0; i < months.length; i++) {
      try {
        final res = await _api.get(
          EndPoints.prayerCalendar(
            year: months[i].year,
            month: months[i].month,
            latitude: latitude,
            longitude: longitude,
            method: method,
          ),
        );
        final stored = await _ingest(res, latitude, longitude, method);
        if (i == 0) currentOk = stored > 0;
      } catch (e) {
        debugPrint('PrayerTimesRepository.refresh month ${months[i]}: $e');
      }
    }
    if (currentOk) {
      await _store.write(metaKey, {
        'lastFetch': now.millisecondsSinceEpoch,
        'lat': latitude,
        'lon': longitude,
        'method': method,
      });
      await _prune(now);
    }
    return currentOk;
  }

  /// Parses an Aladhan calendar response and stores every day. Returns the
  /// number of days stored.
  Future<int> _ingest(dynamic res, double lat, double lon, int method) async {
    final json = res is String ? jsonDecode(res) : res;
    if (json is! Map || json['data'] is! List) return 0;
    final entries = <String, Map<String, dynamic>>{};
    for (final day in json['data'] as List) {
      try {
        final entry = parseDay(day as Map, lat, lon, method);
        if (entry != null) entries[entry.$1] = entry.$2;
      } catch (_) {
        // skip a malformed day, keep the rest
      }
    }
    if (entries.isNotEmpty) await _store.writeAll(entries);
    return entries.length;
  }

  /// Converts one element of the Aladhan `data` array to (key, entry).
  @visibleForTesting
  static (String, Map<String, dynamic>)? parseDay(
    Map day,
    double lat,
    double lon,
    int method,
  ) {
    final timings = day['timings'] as Map?;
    final greg = (day['date'] as Map?)?['gregorian'] as Map?;
    final dateStr = greg?['date'] as String?; // dd-MM-yyyy
    if (timings == null || dateStr == null) return null;
    final parts = dateStr.split('-');
    if (parts.length != 3) return null;
    final d = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final y = int.parse(parts[2]);

    tz.Location? loc;
    final tzName = (day['meta'] as Map?)?['timezone'] as String?;
    if (tzName != null) {
      try {
        loc = tz.getLocation(tzName);
      } catch (_) {}
    }

    int? ms(String name) {
      final raw = timings[name] as String?;
      final mt = raw == null
          ? null
          : RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
      if (mt == null) return null;
      final h = int.parse(mt.group(1)!);
      final mi = int.parse(mt.group(2)!);
      final t = loc != null
          ? tz.TZDateTime(loc, y, m, d, h, mi)
          : DateTime(y, m, d, h, mi);
      return t.millisecondsSinceEpoch;
    }

    final f = ms('Fajr'), s = ms('Sunrise'), dh = ms('Dhuhr'), a = ms('Asr');
    final mg = ms('Maghrib'), i = ms('Isha');
    if (f == null ||
        s == null ||
        dh == null ||
        a == null ||
        mg == null ||
        i == null) {
      return null;
    }
    final key = keyFor(DateTime(y, m, d));
    return (
      key,
      {
        'f': f,
        's': s,
        'd': dh,
        'a': a,
        'm': mg,
        'i': i,
        'method': method,
        'lat': lat,
        'lon': lon,
      },
    );
  }

  Future<void> _prune(DateTime now) async {
    final cutoff = keyFor(DateTime(now.year, now.month, now.day - 3));
    final old = [
      for (final k in _store.keys)
        if (k != metaKey && k.compareTo(cutoff) < 0) k,
    ];
    if (old.isNotEmpty) await _store.deleteAll(old);
  }

  Future<void> clear() => _store.clear();

  DateTime? get lastFetch {
    final ms = _store.read(metaKey)?['lastFetch'];
    return ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  // ── Lookup ────────────────────────────────────────────────────────────────

  bool _matches(Map<String, dynamic> e, double lat, double lon, int method) {
    final elat = (e['lat'] as num?)?.toDouble();
    final elon = (e['lon'] as num?)?.toDouble();
    if (e['method'] != method || elat == null || elon == null) return false;
    return (elat - lat).abs() <= locationTolerance &&
        (elon - lon).abs() <= locationTolerance;
  }

  /// Times for [day]: exact cached day, else the most recent cached day, else
  /// computed on-device. Synchronous and never throws.
  DayPrayerTimes timesFor(
    DateTime day, {
    required double latitude,
    required double longitude,
    required int method,
  }) {
    method = PrayerMethod.resolve(method, latitude, longitude).id;
    final date = DateTime(day.year, day.month, day.day);
    final key = keyFor(date);

    final exact = _store.read(key);
    if (exact != null && _matches(exact, latitude, longitude, method)) {
      return _fromEntry(exact, date, PrayerSource.cache);
    }

    // Most recent cached day (matching method/location): prefer the latest
    // one that is not after [date]; otherwise the earliest one after it.
    String? best;
    String? earliestAfter;
    for (final k in _store.keys) {
      if (k == metaKey) continue;
      final e = _store.read(k);
      if (e == null || !_matches(e, latitude, longitude, method)) continue;
      if (k.compareTo(key) <= 0) {
        if (best == null || k.compareTo(best) > 0) best = k;
      } else if (earliestAfter == null || k.compareTo(earliestAfter) < 0) {
        earliestAfter = k;
      }
    }
    final pick = best ?? earliestAfter;
    if (pick != null) {
      return _fromEntry(_store.read(pick)!, date, PrayerSource.fallbackCache);
    }

    return compute(date, latitude, longitude, method);
  }

  /// Re-anchors a cached entry's times of day onto [date].
  DayPrayerTimes _fromEntry(
    Map<String, dynamic> e,
    DateTime date,
    PrayerSource source,
  ) {
    DateTime at(String k) {
      final t = DateTime.fromMillisecondsSinceEpoch(e[k] as int);
      return DateTime(date.year, date.month, date.day, t.hour, t.minute);
    }

    return DayPrayerTimes(
      date: date,
      fajr: at('f'),
      sunrise: at('s'),
      dhuhr: at('d'),
      asr: at('a'),
      maghrib: at('m'),
      isha: at('i'),
      source: source,
    );
  }

  /// On-device calculation with `adhan_dart` (last resort).
  static DayPrayerTimes compute(
    DateTime date,
    double lat,
    double lon,
    int method,
  ) {
    final pt = PrayerTimes(
      coordinates: Coordinates(lat, lon),
      date: DateTime(date.year, date.month, date.day),
      calculationParameters: PrayerMethod.resolve(method, lat, lon).params(),
      precision: true,
    );
    return DayPrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      fajr: pt.fajr.toLocal(),
      sunrise: pt.sunrise.toLocal(),
      dhuhr: pt.dhuhr.toLocal(),
      asr: pt.asr.toLocal(),
      maghrib: pt.maghrib.toLocal(),
      isha: pt.isha.toLocal(),
      source: PrayerSource.computed,
    );
  }
}
