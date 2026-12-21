import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:quran_app/config/app_controller/app_controller_cubit.dart';
import 'package:quran_app/config/theme/dark_mode.dart';
import 'package:quran_app/config/theme/light_mode.dart';
import 'package:quran_app/core/connection/implementation/dio_consumer.dart';
import 'package:quran_app/core/data/surah_head_data.dart';
import 'package:quran_app/core/models/audio_models.dart';
import 'package:quran_app/core/models/azkar_models.dart';
import 'package:quran_app/core/models/hadith_models.dart';
import 'package:quran_app/core/models/quran_models.dart';
import 'package:quran_app/core/utils/constant/app_enum.dart';
import 'package:quran_app/modules/pages/audio_player/controller/audio_player_cubit.dart';
import 'package:quran_app/modules/pages/audio_player/view/audio_player_screen.dart';
import 'package:quran_app/modules/pages/azkar_details/controller/azkar_details_cubit.dart';
import 'package:quran_app/modules/pages/azkar_details/view/azkar_details_screen.dart';
import 'package:quran_app/modules/pages/hadith_details/controller/hadith_details_cubit.dart';
import 'package:quran_app/modules/pages/hadith_details/view/hadith_details_screen.dart';
import 'package:quran_app/modules/pages/surah/controller/surah_cubit.dart';
import 'package:quran_app/modules/pages/surah/view/surah_screen.dart';
import 'package:quran_app/core/repository/audio_download/audio_download_repository.dart';
import 'package:quran_app/core/repository/azkar/azkar_audio_repository.dart';
import 'package:quran_app/core/repository/hadith_cache/hadith_cache_repository.dart';
import 'package:quran_app/core/repository/hadiths_details/hadiths_details_repository_impl.dart';
import 'package:quran_app/core/utils/functions/responsive.dart';
import 'package:quran_app/core/utils/functions/service_locator.dart';
import 'package:quran_app/core/utils/functions/shared_preferance_utils.dart';
import 'package:quran_app/modules/common/navigation_bar/view/widgets/floating_nav_bar.dart';
import 'package:quran_app/modules/common/on_boarding/controller/on_boarding_cubit.dart';
import 'package:quran_app/modules/common/on_boarding/view/on_boarding_screen.dart';
import 'package:quran_app/modules/pages/azkar/view/azkar_screen.dart';
import 'package:quran_app/modules/pages/hadiths/view/hadiths_screen.dart';
import 'package:quran_app/modules/pages/home/controller/home_cubit.dart';
import 'package:quran_app/modules/pages/home/view/home_screen.dart';
import 'package:quran_app/modules/pages/quran_index/view/quran_index_screen.dart';
import 'package:quran_app/modules/pages/reciters/controller/reciters_cubit.dart';
import 'package:quran_app/modules/pages/reciters/view/reciters_screen.dart';
import 'package:quran_app/modules/pages/settings/view/settings_screen.dart';
import 'package:quran_app/modules/pages/tasbih/view/tasbih_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phone portrait / landscape and tablet landscape / portrait.
const _sizes = <String, Size>{
  'phone 390x844': Size(390, 844),
  'small phone 320x568': Size(320, 568),
  'phone landscape 844x390': Size(844, 390),
  'tablet 1024x768': Size(1024, 768),
  'tablet portrait 768x1024': Size(768, 1024),
};

/// Screens that render without network, GPS or audio.
final _screens = <String, Widget Function()>{
  'home': () =>
      BlocProvider(create: (_) => HomeCubit(), child: const HomeScreen()),
  'azkar': () => const AzkarScreen(),
  'hadiths': () => const HadithsScreen(),
  'quran index': () => const QuranIndexScreen(),
  'reciters': () => BlocProvider(
    create: (_) => RecitersCubit(),
    child: const RecitersScreen(),
  ),
  'tasbih': () => const TasbihScreen(),
  'settings': () => const SettingsScreen(),
  'onboarding': () => BlocProvider(
    create: (_) => OnBoardingCubit(),
    child: const OnBoardingScreen(),
  ),
  'nav bar': () => Scaffold(
    extendBody: true,
    body: const SizedBox.expand(),
    bottomNavigationBar: FloatingNavBar(selectedIndex: 2, onTap: (_) {}),
  ),
};

/// Download state without touching the file system.
class _NoFilesAudioRepository extends AudioDownloadRepository {
  @override
  File? localFile(int reciterId, int moshafId, String fileName) => null;
}

// ── Cubits seeded with loaded data (no network, Hive or audio) ─────────────

const _longArabic =
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ '
    'الرَّحْمَٰنِ الرَّحِيمِ مَالِكِ يَوْمِ الدِّينِ';

class _SeededSurahCubit extends SurahCubit {
  _SeededSurahCubit() : super(surahNumber: 1, surahName: 'الفاتحة') {
    emit(
      state.copyWith(
        status: LoadStatus.success,
        showEnglish: true,
        showTafseer: true,
        showFontPanel: true,
        ayahs: [
          for (var i = 0; i < 7; i++)
            QuranModel(
              textAr: _longArabic,
              textEn: 'In the name of Allah, the Most Gracious',
              tafser: _longArabic,
              audio: '',
              audioFile: '',
            ),
        ],
      ),
    );
  }

  @override
  Future<void> load() async {}
}

class _SeededAudioCubit extends AudioPlayerCubit {
  _SeededAudioCubit() {
    reciterId = 1;
    moshafId = 1;
    serverLink = 'https://example.invalid/';
    emit(
      state.copyWith(
        index: 1,
        surahs: [
          SurahModel(name: 'الفاتحة', url: '001.mp3'),
          SurahModel(name: 'البقرة', url: '002.mp3'),
        ],
        errorMessage: () =>
            'تعذّر تشغيل التلاوة، تحقق من اتصالك بالإنترنت أو حمّل السورة',
      ),
    );
  }
}

class _SeededAzkarCubit extends AzkarDetailsCubit {
  _SeededAzkarCubit() : super(id: 1, title: 'أذكار الصباح') {
    emit(
      state.copyWith(
        status: LoadStatus.success,
        showEnglish: true,
        azkar: [
          for (var i = 0; i < 3; i++)
            AzkarModel(
              aRABICTEXT: _longArabic,
              tRANSLATEDTEXT: 'Praise be to Allah',
              rEPEAT: 3,
            ),
        ],
        counters: const [0, 1, 3],
      ),
    );
  }
}

class _SeededHadithCubit extends HadithDetailsCubit {
  _SeededHadithCubit()
    : super(
        sl<HadithCacheRepository>(),
        slug: 'bukhari',
        bookName: 'صحيح البخاري',
      ) {
    emit(
      state.copyWith(
        status: LoadStatus.success,
        hadiths: [
          for (var i = 1; i <= 3; i++)
            HadithsDetailsModel(number: i, arab: _longArabic * 4),
        ],
      ),
    );
  }
}

final _seededScreens = <String, Widget Function()>{
  'surah reader': () => BlocProvider<SurahCubit>(
    create: (_) => _SeededSurahCubit(),
    child: SurahScreen(surah: SurahHeadData.surahhead, index: 0),
  ),
  'audio player': () => BlocProvider<AudioPlayerCubit>(
    create: (_) => _SeededAudioCubit(),
    child: const AudioPlayerScreen(),
  ),
  'azkar details': () => BlocProvider<AzkarDetailsCubit>(
    create: (_) => _SeededAzkarCubit(),
    child: const AzkarDetailsScreen(title: 'أذكار الاستيقاظ من النوم'),
  ),
  'hadith details': () => BlocProvider<HadithDetailsCubit>(
    create: (_) => _SeededHadithCubit(),
    child: const HadithDetailsScreen(name: 'البخاري'),
  ),
};

Widget _app(Widget home, {bool isDark = false}) => screenUtilHandler(
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: isDark ? dark() : light(),
    home: home,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'quran',
      packageName: 'com.ramykhashan.rafiqalmuslim',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await PreferenceUtils.init();
    if (!sl.isRegistered<AppControllerCubit>()) {
      sl.registerLazySingleton<AppControllerCubit>(AppControllerCubit.new);
    }
    if (!sl.isRegistered<AudioDownloadRepository>()) {
      sl.registerLazySingleton<AudioDownloadRepository>(
        _NoFilesAudioRepository.new,
      );
    }
    if (!sl.isRegistered<AzkarAudioRepository>()) {
      sl.registerLazySingleton<AzkarAudioRepository>(AzkarAudioRepository.new);
    }
    if (!sl.isRegistered<HadithCacheRepository>()) {
      sl.registerLazySingleton<HadithCacheRepository>(
        () => HadithCacheRepository(
          remote: HadithsDetailsRepositoryImpl(dio: DioConsumer(client: Dio())),
        ),
      );
    }
  });

  test('design frame follows device class and orientation', () {
    expect(designSizeFor(const Size(390, 844)), kMobileDesignSize);
    expect(designSizeFor(const Size(844, 390)), const Size(844, 390));
    expect(designSizeFor(const Size(768, 1024)), kTabletDesignSize);
    expect(
      designSizeFor(const Size(1024, 768)),
      Size(kTabletDesignSize.height, kTabletDesignSize.width),
    );
  });

  for (final size in _sizes.entries) {
    for (final screen in {..._screens, ..._seededScreens}.entries) {
      testWidgets('${screen.key} lays out on ${size.key}', (tester) async {
        tester.view
          ..physicalSize = size.value
          ..devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(screen.value()));
        // Let ScreenUtil configure, futures resolve and entry animations run.
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));

        expect(tester.takeException(), isNull);
        expect(find.byType(Scaffold), findsWidgets);

        // Dispose so tickers / timers stop before the test ends.
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }

  testWidgets('home and settings render in dark mode on a tablet', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1024, 768)
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    for (final build in [_screens['home']!, _screens['settings']!]) {
      await tester.pumpWidget(_app(build(), isDark: true));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('large text scale does not overflow the home tab', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(_app(_screens['home']!()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
