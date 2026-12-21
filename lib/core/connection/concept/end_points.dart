class EndPoints {
  EndPoints._();

  /// Repo hosting the QPC V2 page fonts (`p1.ttf` .. `p604.ttf`; the app
  /// bundles pages 1-2 and downloads the rest).
  static const String mushafBaseUrl =
      'https://raw.githubusercontent.com/Ramy-khashan/mushaf-fonts-v2/main/';

  static String mushafPage(int page) => '${mushafBaseUrl}p$page.ttf';

  // ── Quran text (alquran.cloud, whole Quran per edition) ───────────────────
  static const String quranApi = 'https://api.alquran.cloud/v1';
  static String quranEdition(String edition) => '$quranApi/quran/$edition';
  static const String editionArabic = 'quran-uthmani';
  static const String editionEnglish = 'en.sahih';

  // ── Tafsir (Quranpedia) ───────────────────────────────────────────────────
  static const String quranpedia = 'https://quranpedia.net';
  static String tafsirAyah(int book, int surah, int ayah) =>
      '$quranpedia/api/v1/ayah/$surah/$ayah/book/$book';

  /// The whole book: `{ayahs: [{surah, ayah, content: [{text}]}]}`, gzipped.
  static String tafsirBook(int book) =>
      '$quranpedia/dumps/tafsir-book-$book.json.gz';

  /// Per-ayah recitation, addressed by the global ayah number (1..6236).
  static String ayahAudio(int globalAyah) =>
      'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$globalAyah.mp3';

  // ── Azkar (hisnmuslim) ────────────────────────────────────────────────────
  static String azkar(String lang, int id) =>
      'https://www.hisnmuslim.com/api/$lang/$id.json';

  // ── Hadith ────────────────────────────────────────────────────────────────
  static String hadith(String slug, int page, int limit) =>
      'https://hadis-api-id.vercel.app/hadith/$slug?page=$page&limit=$limit';

  // ── Prayer times (Aladhan) ────────────────────────────────────────────────
  static String prayerCalendar({
    required int year,
    required int month,
    required double latitude,
    required double longitude,
    required int method,
  }) =>
      'https://api.aladhan.com/v1/calendar/$year/$month'
      '?latitude=$latitude&longitude=$longitude&method=$method';
}
