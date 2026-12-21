/// "سورة البقرة" from a surah name with or without the word "سورة" (the
/// surah list's names already start with "سُورَةُ").
String surahTitle(String name) {
  final bare = name.replaceAll(RegExp('[ً-ٰٟ]'), '');
  return bare.startsWith('سورة') ? name : 'سورة $name';
}
