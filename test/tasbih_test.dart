import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/utils/constant/storage_key.dart';
import 'package:quran_app/core/utils/functions/convert_to_arabic.dart';
import 'package:quran_app/core/utils/functions/shared_preferance_utils.dart';
import 'package:quran_app/modules/pages/tasbih/controller/tasbih_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
  });

  group('milestone text (33/66/99/100 cycle)', () {
    test('start prompt', () {
      expect(TasbihCubit.milestoneText(0), 'اضغط للتسبيح');
    });

    test('33 / 66 / 99 / 100 milestones', () {
      expect(TasbihCubit.milestoneText(33), contains('سبحان الله'));
      expect(TasbihCubit.milestoneText(66), contains('الحمد لله'));
      expect(TasbihCubit.milestoneText(99), contains('الله أكبر'));
      expect(TasbihCubit.milestoneText(100), contains('أتممت'));
    });

    test('cycle repeats after 100', () {
      expect(TasbihCubit.milestoneText(133), contains('سبحان الله'));
      expect(TasbihCubit.milestoneText(166), contains('الحمد لله'));
      expect(TasbihCubit.milestoneText(199), contains('الله أكبر'));
      expect(TasbihCubit.milestoneText(200), contains('أتممت'));
    });

    test('between milestones shows the current phase', () {
      expect(TasbihCubit.milestoneText(10), 'سبحان الله');
      expect(TasbihCubit.milestoneText(40), 'الحمد لله');
      expect(TasbihCubit.milestoneText(80), 'الله أكبر');
    });

    test('milestone numbers use Arabic-Indic digits', () {
      final t = TasbihCubit.milestoneText(33);
      expect(t, contains('٣٣'));
      expect(RegExp(r'[0-9]').hasMatch(t), isFalse);
    });
  });

  group('counter', () {
    test(
      'a completed tap counts and persists; a cancelled tap does not',
      () async {
        final c = TasbihCubit()..getPrayer();
        c.onTapDown();
        c.onTapUp();
        expect(c.tasbih, 1);
        c.onTapDown();
        c.onTapCancel();
        expect(c.tasbih, 1);
        expect(c.isPressed, isFalse);
        await Future<void>.delayed(Duration.zero); // let the prefs write land
        expect(PreferenceUtils.getString(StorageKey.tasbihCount), '1');
        c.close();
      },
    );

    test('reset sets the counter to zero', () async {
      final c = TasbihCubit()..getPrayer();
      c.onTapUp();
      c.reset();
      expect(c.tasbih, 0);
      await Future<void>.delayed(Duration.zero);
      expect(PreferenceUtils.getString(StorageKey.tasbihCount), '0');
      c.close();
    });
  });

  test('convertToArabic uses U+0660..U+0669', () {
    expect(convertToArabic('0123456789'), '٠١٢٣٤٥٦٧٨٩');
    expect(convertToArabic('a1'), 'a١');
  });
}
