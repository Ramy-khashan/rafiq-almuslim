import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/core/utils/constant/app_fonts.dart';

import '../../../../../config/app_controller/app_controller_cubit.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/settings_cubit.dart';
import 'settings_card.dart';

/// Light / dark / system theme switch.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = SettingsCubit.getInstance(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsGroupHeader(
          icon: Icons.palette_outlined,
          title: 'المظهر',
        ),
        SizedBox(height: 8.height),
        SettingsCard(
          children: [
            Padding(
              padding: EdgeInsets.all(14.width),
              child: SizedBox(
                width: double.infinity,
                child:
                    BlocSelector<
                      AppControllerCubit,
                      AppControllerState,
                      ThemeMode
                    >(
                      bloc: cubit.appController,
                      selector: (s) => s.themeMode,
                      builder: (context, mode) => SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded),
                            label: Text(
                              'فاتح',
                              style: TextStyle(fontFamily: AppFonts.kitab),
                            ),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded),
                            label: Text(
                              'داكن',
                              style: TextStyle(fontFamily: AppFonts.kitab),
                            ),
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (v) => cubit.setTheme(v.first),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
