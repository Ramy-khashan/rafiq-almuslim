import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';
import 'nav_button.dart';

// ─── Floating glass bottom navigation bar ──────────────────────────────────────
class FloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTap;

  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const items = [
    NavItem(
      label: 'الرئيسية',
      icon: PhosphorIconsRegular.house,
      activeIcon: PhosphorIconsFill.house,
    ),
    NavItem(
      label: 'الأحاديث',
      icon: PhosphorIconsRegular.books,
      activeIcon: PhosphorIconsFill.books,
    ),
    NavItem(
      label: 'الأذكار',
      icon: PhosphorIconsRegular.bookOpen,
      activeIcon: PhosphorIconsFill.bookOpen,
    ),
    NavItem(
      label: 'التسابيح',
      icon: PhosphorIconsRegular.fingerprint,
      activeIcon: PhosphorIconsFill.fingerprint,
    ),
    NavItem(
      label: 'الإعدادات',
      icon: PhosphorIconsRegular.gear,
      activeIcon: PhosphorIconsFill.gear,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    // A floating pill: full width on phones, capped and centred on tablets.
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560.width,
            maxHeight: context.byDevice(
              mobilePortrait: 90.height,
              mobileLandscape: 90.height,
              tabletLandscape: 110.height,
              tabletPortrait: 110.height,
            ),
          ),
          child: Container(
            margin: EdgeInsetsDirectional.fromSTEB(
              16.width,
              0,
              16.width,
              0.height,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28.radius),
              border: dark
                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.15))
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? 0.3 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            // Frosted glass: blur what scrolls underneath, tint it lightly.
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28.radius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: Container(
                  decoration: BoxDecoration(
                    color: (dark ? AppColors.cardDark : Colors.white)
                        .withValues(alpha: dark ? .62 : .72),
                    borderRadius: BorderRadius.circular(28.radius),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: dark ? .10 : .6),
                      width: .8,
                    ),
                  ),
                  padding: EdgeInsets.symmetric(
                    vertical: (context.isMobileLandscape ? 6 : 10).height,
                    horizontal: 6.width,
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: Center(
                            child: NavButton(
                              item: items[i],
                              isSelected: selectedIndex == i,
                              onTap: () => onTap(i),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Glass side rail (landscape phones and tablets) ────────────────────────────
class FloatingNavRail extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTap;

  const FloatingNavRail({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final radius = BorderRadius.circular(28);
    // Only the start edge (where the rail sits) needs the notch inset.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SafeArea(
      right: rtl,
      left: !rtl,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 0, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.3 : 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                width: 96,
                decoration: BoxDecoration(
                  color: (dark ? AppColors.cardDark : Colors.white).withValues(
                    alpha: dark ? .62 : .72,
                  ),
                  borderRadius: radius,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: dark ? .10 : .6),
                    width: .8,
                  ),
                ),
                // Scales the tabs down to fit short landscape phones.
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < FloatingNavBar.items.length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: NavButton(
                                item: FloatingNavBar.items[i],
                                isSelected: selectedIndex == i,
                                onTap: () => onTap(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
