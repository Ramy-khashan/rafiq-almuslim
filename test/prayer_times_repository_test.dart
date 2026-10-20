import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/connection/concept/exceptions.dart';
import 'package:quran_app/core/connection/interfaces/api_consumer.dart';
import 'package:quran_app/core/services/prayer/prayer_times_repository.dart';

class FakeApi implements ApiConsumer {
  final Map<String, dynamic> byMonth; // 'yyyy-m' -> response
  bool offline;
  final List<String> calls = [];
  FakeApi(this.byMonth, {this.offline = false});

  @override
  Future get(String path, {Map<String, dynamic>? queryParameters}) async {
    calls.add(path);
    if (offline) throw const NoInternetConnectionException();
    final m = RegExp(r'/calendar/(\d+)/(\d+)').firstMatch(path)!;
    final r = byMonth['${m.group(1)}-${m.group(2)}'];
    if (r == null) throw const NotFoundException();
    return r;
  }

  @override
  Future post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) => throw UnimplementedError();
  @override
  Future put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) => throw UnimplementedError();
  @override
  Future delete(String path, {Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
}

Map<String, dynamic> day(int d, int m, int y, {String fajr = '04:30'}) => {
  'timings': {
    'Fajr': '$fajr (EET)',
    'Sunrise': '06:00 (EET)',
    'Dhuhr': '12:00 (EET)',
    'Asr': '15:30 (EET)',
    'Maghrib': '18:15 (EET)',
    'Isha': '19:45 (EET)',
  },
  'date': {
    'gregorian': {
      'date':
          '${d.toString().padLeft(2, '0')}-${m.toString().padLeft(2, '0')}-$y',
    },
  },
};

Map<String, dynamic> month(
  int y,
  int m,
  List<int> days, {
  String fajr = '04:30',
}) => {
  'code': 200,
  'data': [for (final d in days) day(d, m, y, fajr: fajr)],
};

void main() {
  const lat = 30.04, lon = 31.23;
  final now = DateTime(2026, 10, 19, 10);

  PrayerTimesRepository make(FakeApi api, {PrayerStore? store}) =>
      PrayerTimesRepository(
        api: api,
        store: store ?? MemoryPrayerStore(),
        now: () => now,
      );

  test('refresh caches API days and timesFor returns them', () async {
    final api = FakeApi({
      '2026-10': month(2026, 10, [19, 20, 21]),
      '2026-11': month(2026, 11, [1]),
    });
    final repo = make(api);
    expect(
      await repo.refresh(latitude: lat, longitude: lon, method: 5),
      isTrue,
    );
    expect(api.calls.length, 2);
    expect(api.calls.first, contains('method=5'));
    expect(api.calls.first, contains('/calendar/2026/10'));

    final t = repo.timesFor(
      DateTime(2026, 10, 20),
      latitude: lat,
      longitude: lon,
      method: 5,
    );
    expect(t.source, PrayerSource.cache);
    expect(t.fajr, DateTime(2026, 10, 20, 4, 30));
    expect(t.isha, DateTime(2026, 10, 20, 19, 45));
    expect(repo.lastFetch, now);
  });

  test(
    'offline: uncached day falls back to the most recent cached day',
    () async {
      final api = FakeApi({
        '2026-10': month(2026, 10, [19, 20, 21]),
        '2026-11': month(2026, 11, [1]),
      });
      final store = MemoryPrayerStore();
      final repo = make(api, store: store);
      await repo.refresh(latitude: lat, longitude: lon, method: 5);

      api.offline = true;
      expect(
        await repo.refresh(latitude: lat, longitude: lon, method: 5),
        isFalse,
      );

      // Oct 25 is not cached: use the latest cached day <= Oct 25 (Oct 21).
      final t = repo.timesFor(
        DateTime(2026, 10, 25),
        latitude: lat,
        longitude: lon,
        method: 5,
      );
      expect(t.source, PrayerSource.fallbackCache);
      expect(t.date, DateTime(2026, 10, 25));
      expect(t.dhuhr, DateTime(2026, 10, 25, 12, 0));
    },
  );

  test('fallback picks the latest earlier day, not the earliest', () async {
    final store = MemoryPrayerStore();
    final repo = make(FakeApi({}), store: store);
    for (final e in {19: '04:00', 21: '04:20'}.entries) {
      final r = PrayerTimesRepository.parseDay(
        day(e.key, 10, 2026, fajr: e.value),
        lat,
        lon,
        5,
      )!;
      await store.write(r.$1, r.$2);
    }
    final t = repo.timesFor(
      DateTime(2026, 10, 23),
      latitude: lat,
      longitude: lon,
      method: 5,
    );
    expect(t.fajr, DateTime(2026, 10, 23, 4, 20));
  });

  test('nothing cached: computes on-device with adhan_dart', () {
    final repo = make(FakeApi({}));
    final t = repo.timesFor(
      DateTime(2026, 10, 19),
      latitude: lat,
      longitude: lon,
      method: 5,
    );
    expect(t.source, PrayerSource.computed);
    expect(t.fajr.isBefore(t.sunrise), isTrue);
    expect(t.sunrise.isBefore(t.dhuhr), isTrue);
    expect(t.dhuhr.isBefore(t.asr), isTrue);
    expect(t.asr.isBefore(t.maghrib), isTrue);
    expect(t.maghrib.isBefore(t.isha), isTrue);
  });

  test('cache for another method or far location is ignored', () async {
    final api = FakeApi({
      '2026-10': month(2026, 10, [19]),
    });
    final repo = make(api);
    await repo.refresh(latitude: lat, longitude: lon, method: 5);

    expect(
      repo
          .timesFor(
            DateTime(2026, 10, 19),
            latitude: lat,
            longitude: lon,
            method: 4,
          )
          .source,
      PrayerSource.computed,
    );
    expect(
      repo
          .timesFor(
            DateTime(2026, 10, 19),
            latitude: 21.4,
            longitude: 39.8,
            method: 5,
          )
          .source,
      PrayerSource.computed,
    );
  });

  test('malformed days are skipped, bad response returns false', () async {
    final api = FakeApi({
      '2026-10': {
        'data': [
          {'timings': {}, 'date': {}},
          day(19, 10, 2026),
        ],
      },
      '2026-11': 'garbage',
    });
    final repo = make(api);
    expect(
      await repo.refresh(latitude: lat, longitude: lon, method: 5),
      isTrue,
    );
    expect(
      repo
          .timesFor(
            DateTime(2026, 10, 19),
            latitude: lat,
            longitude: lon,
            method: 5,
          )
          .source,
      PrayerSource.cache,
    );

    final bad = make(FakeApi({'2026-10': 'garbage', '2026-11': 'garbage'}));
    expect(
      await bad.refresh(latitude: lat, longitude: lon, method: 5),
      isFalse,
    );
  });
}
