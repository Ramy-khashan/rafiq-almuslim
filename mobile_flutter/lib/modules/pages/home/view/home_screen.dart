import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/components/alarm_warning_card.dart';
import '../../../../core/components/battery_prompt.dart';
import '../../../../core/components/download_banner.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/services/worship/ramadan_calendar.dart';
import '../../../../core/services/worship/islamic_occasions.dart';
import '../../occasions/view/widgets/occasion_home_card.dart';
import '../../ramadan/view/widgets/ramadan_decor.dart';
import '../controller/home_cubit.dart';
import 'widgets/continue_reading_card.dart';
import 'widgets/features_grid.dart';
import 'widgets/home_header.dart';
import 'widgets/section_title.dart';
import 'widgets/wird_home_card.dart';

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

      child: BatteryPromptOnLaunch(
        // Rebuilds when Ramadan starts or the developer preview changes.
        child: ValueListenableBuilder<int>(
          valueListenable: RamadanCalendar.revision,
          builder: (context, revision, _) {
            final ramadan = RamadanCalendar.isRamadan();
            final occasion = IslamicOccasions.on();
            return _OccasionGreeting(
              occasion: occasion?.occasion,
              child: Scaffold(
                body: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Keyed so the date and decorations follow the preview.
                    SliverToBoxAdapter(
                      child: HomeHeader(key: ValueKey(revision)),
                    ),
                    const SliverToBoxAdapter(child: AlarmWarningCard()),
                    const SliverToBoxAdapter(child: DownloadBanner()),
                    if (ramadan)
                      const SliverToBoxAdapter(child: RamadanHomeCard())
                    else if (occasion != null)
                      SliverToBoxAdapter(
                        child: OccasionHomeCard(today: occasion),
                      ),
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
                              occasionVerse(occasion?.occasion) ??
                                  'وَ کانَ فَضْلُ اللّهِ عَلَیْکَ عَظیماً',
                              style: TextStyle(
                                fontFamily: "aldhabi",
                                fontSize: 35.fontSize,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ).animate().fade(duration: 600.ms, delay: 200.ms),
                    ),
                    const SliverToBoxAdapter(child: WirdHomeCard()),
                    const SliverToBoxAdapter(child: ContinueReadingCard()),
                    const SliverToBoxAdapter(
                      child: SectionTitle(title: 'الميزات'),
                    ),
                    const FeaturesGrid(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Shows the occasion's greeting once, after the first frame.
class _OccasionGreeting extends StatefulWidget {
  const _OccasionGreeting({required this.occasion, required this.child});

  final Occasion? occasion;
  final Widget child;

  @override
  State<_OccasionGreeting> createState() => _OccasionGreetingState();
}

class _OccasionGreetingState extends State<_OccasionGreeting> {
  @override
  void initState() {
    super.initState();
    _greet();
  }

  @override
  void didUpdateWidget(_OccasionGreeting old) {
    super.didUpdateWidget(old);
    if (widget.occasion != old.occasion) _greet();
  }

  void _greet() {
    final o = widget.occasion;
    if (o == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) maybeGreetOccasion(context, o);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
