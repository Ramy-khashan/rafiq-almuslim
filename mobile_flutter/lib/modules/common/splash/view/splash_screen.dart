import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/utils/constant/app_assets.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../../../../core/utils/constant/app_text_styles.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';
import '../../../../core/services/worship/islamic_occasions.dart';
import '../../../pages/occasions/view/widgets/occasion_decor.dart';
import '../../../pages/ramadan/view/widgets/ramadan_decor.dart';
import 'widgets/splash_decorations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    // Always navigate after 2.8 s — never block. Data loads on demand.
    _timer = Timer(const Duration(milliseconds: 2800), _navigate);
  }

  void _navigate() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    RouterHandler.navigate(
      context,
      PreferenceUtils.getString(StorageKey.onboardingFlag) != 'true'
          ? AppRouterKeys.onBoarding
          : AppRouterKeys.navigatorBarScreen,
      routerType: RouterType.goName,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Decorations follow the short side so tablets / landscape stay balanced.
    final side = MediaQuery.sizeOf(context).shortestSide;
    final logo = 170.radius;
    // Ramadan and the Eids get their night sky, lanterns / flags and title.
    final occasion = IslamicOccasions.on()?.occasion;
    final festive = occasion == Occasion.ramadan || (occasion?.isEid ?? false);
    final title = !festive
        ? 'القرآن الكريم'
        : occasion == Occasion.ramadan
        ? 'رمضان كريم'
        : 'عيد ${occasion!.label} مبارك';
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: festive
              ? RamadanColors.gradient
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF033F40),
                    Color(0xFF045C5D),
                    Color(0xFF3FA7A8),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
        ),
        child: Stack(
          children: [
            if (festive)
              // The lanterns (or Eid flags) come down as the month begins.
              Positioned.fill(
                child:
                    CustomPaint(
                          painter: occasion == Occasion.ramadan
                              ? RamadanSkyPainter(
                                  lanternX: const [0.1, 0.24, 0.38],
                                  bandHeight: side * 0.75,
                                )
                              : EidSkyPainter(bandHeight: side * 0.6),
                        )
                        .animate()
                        .fade(duration: 900.ms)
                        .slideY(
                          begin: -0.08,
                          end: 0,
                          duration: 1200.ms,
                          curve: Curves.easeOutBack,
                        ),
              ),
            Positioned(
              top: -side * 0.4,
              left: -side * 0.4,
              child: DecorativeCircle(size: side, opacity: 0.07),
            ),
            Positioned(
              bottom: -side * 0.3,
              right: -side * 0.3,
              child: DecorativeCircle(size: side * 0.9, opacity: 0.07),
            ),
            Center(child: PulseRing(size: 220.radius)),
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                          width: logo,
                          height: logo,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 40,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(24.radius),
                          child: Image.asset(
                            AppAssets.logo,
                            fit: BoxFit.contain,
                            cacheWidth: context.cacheExtent(logo),
                          ),
                        )
                        .animate()
                        .scale(
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1.0, 1.0),
                          duration: 800.ms,
                          curve: Curves.elasticOut,
                        )
                        .fade(duration: 500.ms),
                    SizedBox(height: 32.height),
                    Text(
                          title,
                          style: AppTextStyles.displayLarge(
                            context,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        )
                        .animate(delay: 400.ms)
                        .fade(duration: 600.ms)
                        .slideY(
                          begin: 0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                    SizedBox(height: 10.height),
                    Text(
                          'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيم',
                          style: AppTextStyles.arabicVerse(
                            context,
                            color: Colors.white70,
                          ),
                        )
                        .animate(delay: 700.ms)
                        .fade(duration: 600.ms)
                        .slideY(
                          begin: 0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                    Text(
                          IslamicOccasions.verse(occasion) ??
                              'وَ کانَ فَضْلُ اللّهِ عَلَیْکَ عَظیماً',

                          style: AppTextStyles.arabicVerse(
                            context,
                            color: Colors.white70,
                          ),
                        )
                        .animate(delay: 700.ms)
                        .fade(duration: 600.ms)
                        .slideY(
                          begin: 0.3,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              bottom: 48.height,
              start: 32.width,
              end: 32.width,
              child: const LoadingDots(),
            ),
          ],
        ),
      ),
    );
  }
}
