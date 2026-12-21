import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/data_init/data_init_service.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../../../../core/utils/constant/app_text_styles.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';
import '../controller/on_boarding_cubit.dart';
import 'widgets/on_boarding_images.dart';
import 'widgets/on_boarding_panel.dart';

/// First-run introduction. Its [OnBoardingCubit] is provided by the route.
/// Portrait: images above the text panel; landscape: side by side.
class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateHome() {
    PreferenceUtils.setString(StorageKey.onboardingFlag, "true");
    DataInitService.instance.startBackgroundCache();
    RouterHandler.navigate(
      context,
      AppRouterKeys.navigatorBarScreen,
      routerType: RouterType.goName,
    );
  }

  void _next() {
    if (OnBoardingCubit.get(context).isLast) {
      _navigateHome();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = OnBoardingImages(controller: _pageController);
    final panel = OnBoardingPanel(onNext: _next);
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      body: Stack(
        children: [
          if (context.isLandscape)
            SafeArea(
              child: Row(
                children: [
                  Expanded(child: images),
                  Expanded(
                    child: Center(child: SingleChildScrollView(child: panel)),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                Expanded(child: SafeArea(bottom: false, child: images)),
                ResponsiveCenter(maxWidth: 640, child: panel),
              ],
            ),
          PositionedDirectional(
            top: MediaQuery.paddingOf(context).top + 12.height,
            end: 20.width,
            child: TextButton(
              onPressed: _navigateHome,
              child: Text(
                'تخطَّ',
                style:
                    AppTextStyles.titleSmall(
                      context,
                      color: AppColors.primary,
                    ).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary,
                    ),
              ),
            ).animate().fade(duration: 600.ms),
          ),
        ],
      ),
    );
  }
}
