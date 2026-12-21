import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/settings_cubit.dart';
import 'settings_card.dart';
import 'settings_tiles.dart';

class AzkarSettingsSection extends StatelessWidget {
  const AzkarSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = SettingsCubit.getInstance(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsGroupHeader(
          icon: PhosphorIconsFill.sparkle,
          title: 'الأذكار',
        ).animate().fade(duration: 400.ms).slideX(begin: 0.1, end: 0),
        SizedBox(height: 8.height),
        SettingsCard(
              children: [
                BlocSelector<SettingsCubit, SettingsState, (bool, bool)>(
                  selector: (s) => (s.azkar, !s.busy),
                  builder: (context, v) => ToggleTile(
                    icon: PhosphorIconsRegular.sun,
                    iconColor: const Color(0xFFFFB020),
                    title: 'أذكار يومية',
                    subtitle: 'إشعارات الأذكار كل 4 ساعات',
                    value: v.$1,
                    enabled: v.$2,
                    onChanged: cubit.setAzkar,
                  ),
                ),
                const SettingsDivider(),
                BlocSelector<SettingsCubit, SettingsState, (bool, bool)>(
                  selector: (s) => (s.fridayAzkar, !s.busy),
                  builder: (context, v) => ToggleTile(
                    icon: PhosphorIconsRegular.star,
                    iconColor: const Color(0xFF6366F1),
                    title: 'أذكار الجمعة',
                    subtitle: 'تذكير بقراءة سورة الكهف والصلاة على النبي ﷺ',
                    value: v.$1,
                    enabled: v.$2,
                    onChanged: cubit.setFridayAzkar,
                  ),
                ),
              ],
            )
            .animate(delay: 80.ms)
            .fade(duration: 400.ms)
            .slideY(begin: 0.1, end: 0),
      ],
    );
  }
}
