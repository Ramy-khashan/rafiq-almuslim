import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/data/tafsir_books.dart';
import 'package:quran_app/core/models/mushaf_layout.dart';
import 'package:quran_app/core/services/favorites/favorites.dart';
import 'package:quran_app/core/services/reading/reading_positions.dart';
import 'package:quran_app/core/utils/functions/shared_preferance_utils.dart';
import 'package:quran_app/core/utils/functions/surah_title.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    await PreferenceUtils.clear();
    Favorites.reset();
  });

  group('ReadingPositions', () {
    test('nothing saved: no spot, surahs open at ayah 1', () {
      expect(ReadingPositions.last(ReadingMode.learn), isNull);
      expect(ReadingPositions.ayahIn(ReadingMode.tafsir, 2), 1);
    });

    test('keeps the last spot per mode and the last ayah per surah', () async {
      final before = ReadingPositions.revision.value;
      await ReadingPositions.save(
        ReadingMode.learn,
        const ReadingSpot(surah: 2, ayah: 255, page: 42),
      );
      await ReadingPositions.save(
        ReadingMode.learn,
        const ReadingSpot(surah: 18, ayah: 10, page: 294),
      );
      await ReadingPositions.save(
        ReadingMode.tafsir,
        const ReadingSpot(surah: 1, ayah: 5, page: 1, bookId: 321),
      );
      final learn = ReadingPositions.last(ReadingMode.learn)!;
      expect((learn.surah, learn.ayah, learn.page), (18, 10, 294));
      expect(ReadingPositions.ayahIn(ReadingMode.learn, 2), 255);
      expect(ReadingPositions.ayahIn(ReadingMode.learn, 18), 10);
      expect(ReadingPositions.ayahIn(ReadingMode.tafsir, 2), 1);
      expect(ReadingPositions.last(ReadingMode.tafsir)!.bookId, 321);
      expect(ReadingPositions.revision.value, before + 3);
    });
  });

  group('Favorites', () {
    const ayah = Favorite(
      kind: FavoriteKind.ayah,
      key: '2:255',
      title: 'سورة البقرة - آية ٢٥٥',
      text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ',
      surah: 2,
      ayah: 255,
    );
    const zikr = Favorite(
      kind: FavoriteKind.zikr,
      key: '27:93',
      title: 'أذكار الصباح',
      text: 'أصبحنا وأصبح الملك لله',
    );

    test('toggle adds, newest first, and removes', () async {
      expect(await Favorites.toggle(ayah), isTrue);
      expect(await Favorites.toggle(zikr), isTrue);
      expect(Favorites.all.map((f) => f.key), ['27:93', '2:255']);
      expect(Favorites.contains(FavoriteKind.ayah, '2:255'), isTrue);
      expect(Favorites.contains(FavoriteKind.surah, '2:255'), isFalse);
      expect(await Favorites.toggle(ayah), isFalse);
      expect(Favorites.all.single.kind, FavoriteKind.zikr);
    });

    test('survives a restart', () async {
      await Favorites.toggle(ayah);
      Favorites.reset();
      final f = Favorites.all.single;
      expect((f.kind, f.surah, f.ayah, f.text), (
        FavoriteKind.ayah,
        2,
        255,
        ayah.text,
      ));
      expect(f.savedAt, greaterThan(0));
    });
  });

  test('ayah pages follow the Madinah mushaf', () async {
    final fatiha = await MushafLayoutRepository.pagesOfSurah(1);
    expect(fatiha, List.filled(7, 1));
    final baqarah = await MushafLayoutRepository.pagesOfSurah(2);
    expect(baqarah.length, 286);
    expect(baqarah.first, 2);
    expect(baqarah[254], 42); // Ayat al-Kursi
    expect(baqarah.last, 49);
    expect((await MushafLayoutRepository.pagesOfSurah(114)).first, 604);
  });

  test('tafsir books are unique and all Egyptian picks are listed', () {
    final ids = TafsirBooks.all.map((b) => b.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids, containsAll([10, 321, 18, 334, 320, 27805, 27794, 27757]));
  });

  test('surah titles never repeat the word سورة', () {
    expect(surahTitle('البقرة'), 'سورة البقرة');
    expect(surahTitle('سُورَةُ البَقَرَةِ'), 'سُورَةُ البَقَرَةِ');
    expect(surahTitle('سورة الكهف'), 'سورة الكهف');
  });
}
