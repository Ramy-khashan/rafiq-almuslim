import 'package:flutter/foundation.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/alarm_status_section.dart';
import '../../../../core/components/battery_prompt.dart';
import '../../../../core/components/collapsing_header.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/constant/app_layout.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/settings_cubit.dart';
import 'widgets/about_section.dart';
import 'widgets/appearance_section.dart';
import 'widgets/azkar_settings_section.dart';
import 'widgets/dedication_card.dart';
import 'widgets/downloads_section.dart';
import 'widgets/prayer_settings_section.dart';
import 'widgets/settings_card.dart';
import 'widgets/worship_settings_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsCubit()..load(),
      child: BlocListener<SettingsCubit, SettingsState>(
        listenWhen: (p, c) => c.notice != null && p.notice != c.notice,
        listener: _onNotice,
        child: Scaffold(
          backgroundColor: context.palette.scaffold,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const CollapsingHeader(
                title: 'الإعدادات',
                icon: PhosphorIconsFill.gear,
                expandedHeight: 130,
              ),
              SliverPadding(
                padding: context.contentPadding(
                  top: 20.height,
                  bottom: AppLayout.navBarBottomPadding(context),
                ),
                sliver: SliverList.list(
                  children: [
                    const _BusyIndicator(),
                    const AzkarSettingsSection(),
                    SizedBox(height: 24.height),
                    const PrayerSettingsSection(),
                    SizedBox(height: 24.height),
                    const WorshipSettingsSection(),
                    SizedBox(height: 24.height),
                    const DeveloperSection(),

                    if (kDebugMode) ...[
                      const SettingsGroupHeader(
                        icon: PhosphorIconsRegular.shieldCheck,
                        title: 'حالة التنبيهات',
                      ),
                      SizedBox(height: 8.height),
                      const SettingsCard(children: [AlarmStatusSection()]),
                      SizedBox(height: 24.height),
                    ],
                    const AppearanceSection()
                        .animate(delay: 240.ms)
                        .fade(duration: 400.ms)
                        .slideY(begin: 0.05, end: 0),
                    SizedBox(height: 24.height),
                    const DownloadsSection(),
                    SizedBox(height: 24.height),
                    const AboutSection()
                        .animate(delay: 340.ms)
                        .fade(duration: 400.ms)
                        .slideY(begin: 0.05, end: 0),
                    SizedBox(height: 24.height),
                    const DedicationCard()
                        .animate(delay: 440.ms)
                        .fade(duration: 400.ms)
                        .slideY(begin: 0.05, end: 0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _onNotice(BuildContext context, SettingsState state) {
    final notice = state.notice!;
    switch (notice.type) {
      case SettingsNoticeType.error:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                notice.message ?? '',
                style: const TextStyle(fontFamily: AppFonts.arabic),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      case SettingsNoticeType.batteryPrompt:
        BatteryPrompt.show(context, force: true);
    }
  }
}

class _BusyIndicator extends StatelessWidget {
  const _BusyIndicator();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SettingsCubit, SettingsState, bool>(
      selector: (s) => s.busy,
      builder: (context, busy) => busy
          ? Padding(
              padding: EdgeInsets.only(bottom: 12.height),
              child: const LinearProgressIndicator(color: AppColors.primary),
            )
          : const SizedBox.shrink(),
    );
  }
}
