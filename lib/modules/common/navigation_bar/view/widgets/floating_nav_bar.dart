import 'package:flutter/material.dart';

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

  static const _items = [
    NavItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    NavItem(
      label: 'الأحاديث',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    NavItem(
      label: 'الأذكار',
      icon: Icons.auto_stories_outlined,
      activeIcon: Icons.auto_stories_rounded,
    ),
    NavItem(
      label: 'التسابيح',
      icon: Icons.fingerprint_outlined,
      activeIcon: Icons.fingerprint,
    ),
    NavItem(
      label: 'الإعدادات',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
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
              mobilePortrait: 110.height,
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
              14.height,
            ),
            decoration: BoxDecoration(
              color: dark ? AppColors.cardDark : Colors.white,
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
            padding: EdgeInsets.symmetric(
              vertical: (context.isMobileLandscape ? 6 : 10).height,
              horizontal: 6.width,
            ),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: Center(
                      child: NavButton(
                        item: _items[i],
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
    );
  }
}
