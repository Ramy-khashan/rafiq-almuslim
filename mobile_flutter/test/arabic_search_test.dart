import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/utils/functions/arabic_search.dart';

void main() {
  test('ignores tashkeel and letter variants', () {
    const text =
        'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى';
    expect(ArabicSearch('الاعمال بالنيات').matches(text), isTrue);
    expect(ArabicSearch('انما').matches(text), isTrue);
    expect(ArabicSearch('نوي').matches(text), isTrue); // ى ~ ي
    expect(ArabicSearch('الصلاة').matches(text), isFalse);
    expect(
      ArabicSearch('الصلاه').matches('أقيموا الصَّلَاةَ'),
      isTrue,
    ); // ة ~ ه
  });

  test('highlights the original text', () {
    const text = 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ';
    final r = ArabicSearch('الاعمال').ranges(text);
    expect(r, hasLength(1));
    expect(text.substring(r.first.$1, r.first.$2), 'الأَعْمَالُ');
  });
}
