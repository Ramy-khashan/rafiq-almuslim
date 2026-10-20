import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../pages/audio_player/view/widgets/mini_player.dart';
import '../controller/navigation_bar_cubit.dart';
import 'widgets/floating_nav_bar.dart';

/// Bottom-navigation shell. Its [NavigationBarCubit] is provided by the route
/// (see `app_router.dart`).
class NavigationBarScreen extends StatelessWidget {
  const NavigationBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationBarCubit, NavigationBarState>(
      builder: (context, state) {
        final cubit = NavigationBarCubit.get(context);
        // Back goes to Home first; only from Home does it leave the app.
        return PopScope(
          canPop: state.selectedIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cubit.changePage(0);
          },
          child: Scaffold(
            extendBody: true,
            body: IndexedStack(
              index: state.selectedIndex,
              children: [
                for (var i = 0; i < NavigationBarCubit.pages.length; i++)
                  state.visited.contains(i)
                      ? NavigationBarCubit.pages[i]
                      : const SizedBox.shrink(),
              ],
            ),
            // The mini player sits on the nav bar while a recitation is
            // loaded; extendBody reports both heights to the tabs' padding.
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MiniPlayer(),
                FloatingNavBar(
                  selectedIndex: state.selectedIndex,
                  onTap: cubit.changePage,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
