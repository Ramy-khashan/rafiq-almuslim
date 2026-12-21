import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/core/utils/constant/app_colors.dart';

import '../../../../core/components/confirm_dialog.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_layout.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/tasbih_cubit.dart';
import 'widgets/milestone_text.dart';
import 'widgets/tasbih_counter_panel.dart';
import 'widgets/tasbih_tap_button.dart';

/// Electronic tasbih. The counter, the button and the milestone each listen
/// to their own slice of the cubit, so a tap repaints only what changed.
class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TasbihCubit()..getPrayer(),
      child: const _TasbihView(),
    );
  }
}

class _TasbihView extends StatelessWidget {
  const _TasbihView();

  Future<void> _reset(BuildContext context) async {
    final ctrl = TasbihCubit.get(context);
    HapticFeedback.mediumImpact();
    if (ctrl.tasbih == 0) return;
    final ok = await showConfirmDialog(
      context,
      title: 'إعادة تعيين العداد',
      body: 'هل تريد إعادة العداد إلى الصفر؟',
      confirmLabel: 'إعادة تعيين',
    );
    if (ok) ctrl.reset();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = AppLayout.navBarBottomPadding(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: context.palette.scaffold,
      appBar: context.isMobileLandscape
          ? null
          : GradientAppBar(
              title: 'التسابيح',

              leadingIconColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : AppColors.primaryDark,
              showBack: false,
              actions: [
                Builder(
                  builder: (context) => IconButton(
                    onPressed: () => _reset(context),
                    icon: Icon(
                      PhosphorIconsRegular.arrowClockwise,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.white,
                    ),
                    tooltip: 'إعادة تعيين',
                  ),
                ),
              ],
            ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: context.isLandscape
            ? Padding(
                padding: EdgeInsets.only(bottom: bottom),
                child: Row(
                  children: [
                    const Expanded(child: TasbihCounterPanel(rounded: false)),
                    Expanded(
                      child: Column(
                        children: [
                          const Expanded(child: TasbihTapButton()),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.width,
                              vertical: 8.height,
                            ),
                            child: const MilestoneText(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  const TasbihCounterPanel(),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24.width,
                      30.height,
                      24.width,
                      context.isTablet ? 0 : 60.height,
                      // (bottom - 24.height).clamp(0.0, double.infinity),
                    ),
                    child: const MilestoneText(),
                  ),
                  Expanded(
                    flex: context.isTablet ? 1 : 0,
                    child: TasbihTapButton(),
                  ),
                ],
              ),
      ),
    );
  }
}
