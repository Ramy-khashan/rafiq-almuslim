import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/config/app_controller/app_controller_cubit.dart';
import 'package:quran_app/config/routing/app_router.dart';
import 'package:quran_app/config/routing/app_router_keys.dart';
import 'package:quran_app/core/models/quran_models.dart';
import 'package:quran_app/core/models/route_args.dart';
import 'package:quran_app/core/utils/constant/storage_key.dart';
import 'package:quran_app/core/utils/functions/shared_preferance_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

FullQuranModel _surah(int id, List<int> pages) => FullQuranModel(
  arabicName: '$id',
  pages: pages,
  id: id,
  name: '$id',
  revelationOrder: id,
  revelationPlace: 'makkah',
  versesCount: 1,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
  });

  group('AppControllerCubit theme', () {
    test('defaults to light when nothing is saved', () async {
      await PreferenceUtils.setString(StorageKey.theme, '');
      expect(AppControllerCubit().state.themeMode, ThemeMode.light);
    });

    test('reads the saved theme synchronously', () async {
      await PreferenceUtils.setString(StorageKey.theme, 'dark');
      expect(AppControllerCubit().state.themeMode, ThemeMode.dark);
      await PreferenceUtils.setString(StorageKey.theme, 'system');
      expect(AppControllerCubit().state.themeMode, ThemeMode.system);
    });

    test('setTheme emits and persists', () async {
      final cubit = AppControllerCubit();
      await cubit.setTheme(ThemeMode.dark);
      expect(cubit.state.isDark, isTrue);
      expect(PreferenceUtils.getString(StorageKey.theme), 'dark');
      await cubit.toggleTheme();
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(PreferenceUtils.getString(StorageKey.theme), 'light');
      await cubit.close();
    });
  });

  group('MushafReaderArgs.atPage', () {
    final surahs = [
      _surah(1, [1, 1]),
      _surah(2, [2, 49]),
      _surah(3, [50, 76]),
    ];

    test('picks the surah containing the page', () {
      final args = MushafReaderArgs.atPage(surahs, 60);
      expect(args.index, 2);
      expect(args.initialPage, 60);
    });

    test('falls back to the first surah', () {
      expect(MushafReaderArgs.atPage(surahs, 0).index, 0);
    });
  });

  test('every router key is a registered named route', () {
    const keys = [
      AppRouterKeys.splash,
      AppRouterKeys.onBoarding,
      AppRouterKeys.navigatorBarScreen,
      AppRouterKeys.downloads,
      AppRouterKeys.mushafIndex,
      AppRouterKeys.mushafReader,
      AppRouterKeys.quranIndex,
      AppRouterKeys.surah,
      AppRouterKeys.reciters,
      AppRouterKeys.reciterSurahs,
      AppRouterKeys.audioPlayer,
      AppRouterKeys.qiblah,
      AppRouterKeys.azkarDetails,
      AppRouterKeys.hadithDetails,
    ];
    for (final k in keys) {
      expect(appRouter.namedLocation(k), k == '/' ? '/' : '/$k');
    }
  });
}
