import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/services/notification/notification_router.dart';
import '../../../pages/audio_player/view/widgets/mini_player.dart';
import '../../../pages/notification_details/view/notification_details_screen.dart';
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
        return _NotificationTapListener(
          onOpenAzkar: () => cubit.changePage(2),
          child: PopScope(
            canPop: state.selectedIndex == 0,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) cubit.changePage(0);
            },
            child: Builder(
              builder: (context) {
                final pages = IndexedStack(
                  index: state.selectedIndex,
                  children: [
                    for (var i = 0; i < NavigationBarCubit.pages.length; i++)
                      state.visited.contains(i)
                          ? NavigationBarCubit.pages[i]
                          : const SizedBox.shrink(),
                  ],
                );
                // Wider than tall (landscape phone or tablet): tabs move to a
                // glass rail on the side so they don't cover the content.
                final rail = MediaQuery.sizeOf(context).aspectRatio > 1;
                return Scaffold(
                  extendBody: true,
                  body: rail
                      ? Row(
                          children: [
                            FloatingNavRail(
                              selectedIndex: state.selectedIndex,
                              onTap: cubit.changePage,
                            ),
                            Expanded(child: pages),
                          ],
                        )
                      : pages,
                  // The mini player sits on the nav bar while a recitation is
                  // loaded; extendBody reports both heights to the tabs' padding.
                  bottomNavigationBar: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const MiniPlayer(),
                      if (!rail)
                        FloatingNavBar(
                          selectedIndex: state.selectedIndex,
                          onTap: cubit.changePage,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Opens a tapped notification's text once the shell is on screen.
class _NotificationTapListener extends StatefulWidget {
  const _NotificationTapListener({
    required this.onOpenAzkar,
    required this.child,
  });

  final VoidCallback onOpenAzkar;
  final Widget child;

  @override
  State<_NotificationTapListener> createState() =>
      _NotificationTapListenerState();
}

class _NotificationTapListenerState extends State<_NotificationTapListener> {
  @override
  void initState() {
    super.initState();
    NotificationRouter.pending.addListener(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    NotificationRouter.pending.removeListener(_open);
    super.dispose();
  }

  void _open() {
    if (!mounted || NotificationRouter.pending.value == null) return;
    final payload = NotificationRouter.take()!;
    // The wird and tarawih reminders open their own screens.
    final screen = switch (payload.kind) {
      NotificationKind.wird => AppRouterKeys.wird,
      NotificationKind.tarawih => AppRouterKeys.ramadan,
      NotificationKind.occasion => AppRouterKeys.occasions,
      _ => null,
    };
    if (screen != null) {
      RouterHandler.navigate(context, screen);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationDetailsScreen(
          payload: payload,
          onOpenAzkar: widget.onOpenAzkar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
