import 'package:flutter/material.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_enum.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Surah index drawer of the text reader.
class SurahDrawer extends StatelessWidget {
  const SurahDrawer({super.key, required this.surah, required this.index});
  final List<QuranSurahModel> surah;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final nameStyle = TextStyle(
      fontSize: 19.fontSize,
      fontFamily: AppFonts.kitab,
      color: palette.text,
    );
    return Drawer(
      width: context.byDevice(mobilePortrait: null, tabletPortrait: 380.0),
      backgroundColor: palette.surface,
      child: Column(
        children: [
          DrawerTitle(color: palette.surface),
          Expanded(
            child: ListView.separated(
              itemCount: surah.length,
              separatorBuilder: (context, index) =>
                  const Divider(color: AppColors.secondary, thickness: 1.4),
              itemBuilder: (context, i) => ListTile(
                selected: i == index,
                onTap: () => RouterHandler.navigate(
                  context,
                  AppRouterKeys.surah,
                  routerType: RouterType.pushReplacementNamed,
                  extra: SurahArgs(surahs: surah, index: i),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      surah[i].nameAr,
                      style: nameStyle,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                    ),
                    SizedBox(height: 7.height),
                    Text(
                      surah[i].nameEn,
                      style: nameStyle,
                      textAlign: TextAlign.left,
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
                leading: CircleAvatar(
                  radius: 20.radius,
                  child: Text(
                    surah[i].id.toString(),
                    style: TextStyle(fontSize: 14.fontSize),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "القرآن" banner at the top of the surah drawers.
class DrawerTitle extends StatelessWidget {
  const DrawerTitle({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final r = Radius.circular(35.radius);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        boxShadow: [
          BoxShadow(
            blurRadius: 5,
            spreadRadius: 3,
            color: Colors.black.withValues(
              alpha: context.isDarkTheme ? 0.5 : 0.25,
            ),
          ),
        ],
        borderRadius: BorderRadius.only(bottomLeft: r, bottomRight: r),
      ),
      child: SafeArea(
        bottom: false,
        child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            title: Center(
              child: Text(
                "القرآن",
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 47.fontSize,
                  letterSpacing: 1.2,
                  fontFamily: AppFonts.arabic,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
