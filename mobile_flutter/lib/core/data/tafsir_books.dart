/// A tafsir book from Quranpedia (quranpedia.net).
class TafsirBook {
  const TafsirBook({
    required this.id,
    required this.name,
    required this.author,
    required this.sizeLabel,
  });

  /// Quranpedia book id.
  final int id;
  final String name;
  final String author;

  /// Approximate whole-book download size.
  final String sizeLabel;
}

/// The tafsirs offered: well known and used in Egypt, short to long.
class TafsirBooks {
  TafsirBooks._();

  /// The short tafsir shown under each ayah, downloaded with the Quran text.
  static const muntakhab = TafsirBook(
    id: 10,
    name: 'المنتخب في تفسير القرآن الكريم',
    author: 'المجلس الأعلى للشئون الإسلامية - مصر',
    sizeLabel: '٠٫٦ م.ب',
  );

  static const all = [
    muntakhab,
    TafsirBook(
      id: 321,
      name: 'التفسير الوسيط',
      author: 'محمد سيد طنطاوي - شيخ الأزهر',
      sizeLabel: '١٣ م.ب',
    ),
    TafsirBook(
      id: 18,
      name: 'تفسير الشعراوي',
      author: 'محمد متولي الشعراوي',
      sizeLabel: '٧ م.ب',
    ),
    TafsirBook(
      id: 334,
      name: 'تفسير المراغي',
      author: 'أحمد مصطفى المراغي',
      sizeLabel: '٦ م.ب',
    ),
    TafsirBook(
      id: 320,
      name: 'التفسير الواضح',
      author: 'محمد محمود حجازي - من علماء الأزهر',
      sizeLabel: '٣ م.ب',
    ),
    TafsirBook(
      id: 27805,
      name: 'تفسير القرآن الكريم',
      author: 'عبد الله محمود شحاتة - جامعة القاهرة',
      sizeLabel: '٤٫٥ م.ب',
    ),
    TafsirBook(
      id: 27794,
      name: 'المصحف المفسّر',
      author: 'محمد فريد وجدي',
      sizeLabel: '٠٫٧ م.ب',
    ),
    TafsirBook(
      id: 27757,
      name: 'حاشية الصاوي على تفسير الجلالين',
      author: 'أحمد الصاوي - من علماء الأزهر',
      sizeLabel: '٢٫٨ م.ب',
    ),
  ];

  static TafsirBook byId(int id) =>
      all.firstWhere((b) => b.id == id, orElse: () => muntakhab);
}
