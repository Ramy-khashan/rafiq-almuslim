import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'config/app_controller/app_controller_cubit.dart';
import 'config/routing/app_router.dart';
import 'config/theme/dark_mode.dart';
import 'config/theme/light_mode.dart';
import 'core/services/data_init/data_init_service.dart';
import 'core/services/prayer/alarm_maintenance.dart';
import 'core/utils/constant/app_string.dart';
import 'core/utils/constant/storage_key.dart';
import 'core/utils/functions/responsive.dart';
import 'core/utils/functions/service_locator.dart';
import 'core/utils/functions/shared_preferance_utils.dart';
import 'modules/pages/audio_player/controller/audio_player_cubit.dart';
import 'modules/pages/home/controller/home_cubit.dart';

class QuranApp extends StatefulWidget {
  const QuranApp({super.key});

  /// Root navigator (owned by [appRouter]); usable outside the widget tree,
  /// e.g. from notification taps.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> with WidgetsBindingObserver {
  static final ThemeData _lightTheme = light();
  static final ThemeData _darkTheme = dark();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (PreferenceUtils.getString(StorageKey.onboardingFlag) == 'true') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future<void>.delayed(const Duration(seconds: 3), () {
          if (mounted) DataInitService.instance.startBackgroundCache();
        });
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(AlarmMaintenance.run());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppControllerCubit>.value(value: sl<AppControllerCubit>()),
        BlocProvider<AudioPlayerCubit>.value(value: sl<AudioPlayerCubit>()),
        BlocProvider(
          create: (context) => HomeCubit()
            ..getLocationAndPrayTime()
            ..startMidnightWatch(),
        ),
      ],
      // Picks the design frame per device / orientation (see responsive.dart).
      child: screenUtilHandler(
        child: BlocSelector<AppControllerCubit, AppControllerState, ThemeMode>(
          selector: (state) => state.themeMode,
          builder: (context, themeMode) {
            return MaterialApp.router(
              title: AppString.appTitle,
              debugShowCheckedModeBanner: false,
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: _lightTheme,
              darkTheme: _darkTheme,
              themeMode: themeMode,
              routerConfig: appRouter,
            );
          },
        ),
      ),
    );
  }
}
