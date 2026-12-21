import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/route_args.dart';
import '../../core/repository/hadith_cache/hadith_cache_repository.dart';
import '../../core/utils/functions/service_locator.dart';
import '../../modules/common/downloads/view/downloads_screen.dart';
import '../../modules/common/navigation_bar/controller/navigation_bar_cubit.dart';
import '../../modules/common/navigation_bar/view/navigation_bar_screen.dart';
import '../../modules/common/on_boarding/controller/on_boarding_cubit.dart';
import '../../modules/common/on_boarding/view/on_boarding_screen.dart';
import '../../modules/common/splash/view/splash_screen.dart';
import '../../modules/pages/audio_player/view/audio_player_screen.dart';
import '../../modules/pages/azkar_details/controller/azkar_details_cubit.dart';
import '../../modules/pages/azkar_details/view/azkar_details_screen.dart';
import '../../modules/pages/hadith_details/controller/hadith_details_cubit.dart';
import '../../modules/pages/hadith_details/view/hadith_details_screen.dart';
import '../../modules/pages/hifz/controller/hifz_cubit.dart';
import '../../modules/pages/hifz/view/hifz_screen.dart';
import '../../modules/pages/mushaf_index/controller/mushaf_index_cubit.dart';
import '../../modules/pages/mushaf_index/view/mushaf_index_screen.dart';
import '../../modules/pages/mushaf_reader/controller/mushaf_reader_cubit.dart';
import '../../modules/pages/mushaf_reader/view/mushaf_reader_screen.dart';
import '../../modules/pages/qiblah/view/qiblah_screen.dart';
import '../../modules/pages/quran_index/view/quran_index_screen.dart';
import '../../modules/pages/occasions/view/occasions_screen.dart';
import '../../modules/pages/ramadan/view/ramadan_screen.dart';
import '../../modules/pages/reciter_surahs/controller/reciter_surahs_cubit.dart';
import '../../modules/pages/reciter_surahs/view/reciter_surahs_screen.dart';
import '../../modules/pages/reciters/controller/reciters_cubit.dart';
import '../../modules/pages/reciters/view/reciters_screen.dart';
import '../../modules/pages/surah/controller/surah_cubit.dart';
import '../../modules/pages/favorites/view/favorites_screen.dart';
import '../../modules/pages/surah/view/surah_screen.dart';
import '../../modules/pages/tafsir/view/tafsir_index_screen.dart';
import '../../modules/pages/tafsir/view/tafsir_reader_screen.dart';
import '../../modules/pages/wird/view/wird_screen.dart';
import '../../quran_app.dart';
import 'app_router_keys.dart';

/// All app routes. Screens that need data receive it as a typed `extra`
/// (see `core/models/route_args.dart`); navigate with `RouterHandler.navigate`.
/// Each route creates the cubit its screen needs, so screens only consume it.
final GoRouter appRouter = GoRouter(
  navigatorKey: QuranApp.navigatorKey,
  initialLocation: AppRouterKeys.splash,
  routes: <RouteBase>[
    getRouteInstance(AppRouterKeys.splash, (_) => const SplashScreen()),
    getFadeRouteInstance(
      AppRouterKeys.onBoarding,
      (_) => BlocProvider(
        create: (_) => OnBoardingCubit(),
        child: const OnBoardingScreen(),
      ),
    ),
    // The bottom navigation bar keeps its 5 lazy tabs in one IndexedStack
    // (see NavigationBarCubit), so it is a single route.
    getFadeRouteInstance(
      AppRouterKeys.navigatorBarScreen,
      (_) => BlocProvider(
        create: (_) => NavigationBarCubit(),
        child: const NavigationBarScreen(),
      ),
      duration: const Duration(milliseconds: 450),
    ),
    getRouteInstance(AppRouterKeys.downloads, (_) => const DownloadsScreen()),
    getRouteInstance(
      AppRouterKeys.mushafIndex,
      (_) => BlocProvider(
        create: (_) => MushafIndexCubit()..load(),
        child: const MushafIndexScreen(),
      ),
    ),
    getRouteInstance(AppRouterKeys.mushafReader, (state) {
      final args = state.extra as MushafReaderArgs;
      final pages = args.surahs[args.index].pages;
      final range = args.pageRange;
      return BlocProvider(
        create: (_) => MushafReaderCubit(
          surahIndex: args.index,
          firstPage: range?.$1 ?? pages.first as int,
          lastPage: range?.$2 ?? pages.last as int,
          initialPage: args.initialPage,
          spansSurahs: range != null,
        ),
        child: MushafReaderScreen(
          surah: args.surahs,
          index: args.index,
          wird: args.wird,
        ),
      );
    }),
    getRouteInstance(AppRouterKeys.quranIndex, (_) => const QuranIndexScreen()),
    getRouteInstance(AppRouterKeys.surah, (state) {
      final args = state.extra as SurahArgs;
      return BlocProvider(
        create: (_) => SurahCubit(
          // surahNumber is 1-based.
          surahNumber: args.index + 1,
          surahName: args.surahs[args.index].nameAr,
          initialAyah: args.initialAyah,
        )..load(),
        child: SurahScreen(surah: args.surahs, index: args.index),
      );
    }),
    getRouteInstance(
      AppRouterKeys.reciters,
      (_) => BlocProvider(
        create: (_) => RecitersCubit(),
        child: const RecitersScreen(),
      ),
    ),
    getRouteInstance(AppRouterKeys.reciterSurahs, (state) {
      final args = state.extra as ReciterSurahsArgs;
      return BlocProvider(
        create: (_) => ReciterSurahsCubit()
          ..readJson(
            surahList: args.reciter.moshaf![args.moshafIndex].surahList,
          ),
        child: ReciterSurahsScreen(
          quranAudioModel: args.reciter,
          moshafIndex: args.moshafIndex,
        ),
      );
    }),
    // Uses the app-wide AudioPlayerCubit; callers start playback with
    // `AudioPlayerCubit.open` before navigating here.
    getRouteInstance(
      AppRouterKeys.audioPlayer,
      (_) => const AudioPlayerScreen(),
    ),
    getRouteInstance(AppRouterKeys.qiblah, (_) => const QiblahScreen()),
    getRouteInstance(AppRouterKeys.azkarDetails, (state) {
      final args = state.extra as AzkarDetailsArgs;
      return BlocProvider(
        create: (_) =>
            AzkarDetailsCubit(id: args.id, title: args.title)..load(),
        child: AzkarDetailsScreen(title: args.title),
      );
    }),
    getRouteInstance(AppRouterKeys.hifz, (state) {
      final args = state.extra as HifzArgs;
      return BlocProvider(
        create: (_) => HifzCubit(
          surahNumber: args.surahNumber,
          surahName: args.surahName,
          settings: args.settings,
        )..start(),
        child: HifzScreen(surahName: args.surahName, ayahs: args.ayahs),
      );
    }),
    getRouteInstance(AppRouterKeys.tafsir, (_) => const TafsirIndexScreen()),
    getRouteInstance(AppRouterKeys.wird, (_) => const WirdScreen()),
    getRouteInstance(AppRouterKeys.ramadan, (_) => const RamadanScreen()),
    getRouteInstance(AppRouterKeys.occasions, (_) => const OccasionsScreen()),
    getRouteInstance(
      AppRouterKeys.favorites,
      (_) => const FavoritesScreen(),
    ),
    getRouteInstance(AppRouterKeys.tafsirReader, (state) {
      final args = state.extra as TafsirReaderArgs;
      return TafsirReaderScreen(
        surahNumber: args.surahNumber,
        surahName: args.surahName,
        bookId: args.bookId,
        initialAyah: args.initialAyah,
      );
    }),
    getRouteInstance(AppRouterKeys.hadithDetails, (state) {
      final args = state.extra as HadithDetailsArgs;
      return BlocProvider(
        create: (_) => HadithDetailsCubit(
          sl<HadithCacheRepository>(),
          slug: args.slug,
          bookName: args.name,
        )..loadFirstPage(),
        child: HadithDetailsScreen(name: args.name),
      );
    }),
  ],
);

String _path(String name) => name.startsWith('/') ? name : '/$name';

GoRoute getRouteInstance(
  String path,
  Widget Function(GoRouterState state) screen,
) => GoRoute(
  path: _path(path),
  name: path,
  builder: (BuildContext context, GoRouterState state) => screen(state),
);

/// Same as [getRouteInstance] but with a cross-fade instead of the platform
/// page transition (splash -> onboarding -> home).
GoRoute getFadeRouteInstance(
  String path,
  Widget Function(GoRouterState state) screen, {
  Duration duration = const Duration(milliseconds: 500),
}) => GoRoute(
  path: _path(path),
  name: path,
  pageBuilder: (BuildContext context, GoRouterState state) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        child: screen(state),
        transitionDuration: duration,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
);
