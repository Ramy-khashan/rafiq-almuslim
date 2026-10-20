import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/alarm_warning_card.dart';
import '../../../../core/components/battery_prompt.dart';
import '../../../../core/components/download_banner.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_text_styles.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/home_cubit.dart';
import 'widgets/continue_reading_card.dart';
import 'widgets/features_grid.dart';
import 'widgets/home_header.dart';
import 'widgets/section_title.dart';

/// Home tab. Uses the app-wide [HomeCubit] (provided in `QuranApp`).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (prev, curr) =>
          curr.message != null && prev.message != curr.message,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.message!.text),
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
      // Asks for "Unrestricted" battery (daily) while alerts may be stopped.
      child: BatteryPromptOnLaunch(
        child: Scaffold(
          body: CustomScrollView(
            physics: BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: HomeHeader()),
              SliverToBoxAdapter(child: AlarmWarningCard()),
              SliverToBoxAdapter(child: DownloadBanner()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: context.contentPadding(
                    top: 20.height,
                    bottom: 4.height,
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                        style: AppTextStyles.arabicVerse(
                          context,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ).animate().fade(duration: 600.ms, delay: 200.ms),
              ),
              SliverToBoxAdapter(child: ContinueReadingCard()),
              SliverToBoxAdapter(child: SectionTitle(title: 'الميزات')),
              FeaturesGrid(),
            ],
          ),
        ),
      ),
    );
  }
}
