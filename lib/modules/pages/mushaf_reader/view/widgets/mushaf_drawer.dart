import 'package:flutter/material.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_enum.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../surah/view/widgets/surah_drawer.dart' show DrawerTitle;

/// Surah index drawer of the mushaf reader.
class SurahDrawer extends StatelessWidget {
  const SurahDrawer({super.key, required this.surah, required this.index});
  final List<FullQuranModel> surah;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final nameStyle = TextStyle(
      fontSize: 19.fontSize,
      color: palette.text,
      fontFamily: AppFonts.quran,
    );
    final numberStyle = TextStyle(fontSize: 16.fontSize);
    return Drawer(
      width: context.byDevice(mobilePortrait: null, tabletPortrait: 380.0),
      backgroundColor: palette.surface,
      child: Column(
        children: [
          DrawerTitle(color: palette.surface),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: surah.length,
              itemBuilder: (context, i) => ListTile(
                selected: i == index,
                onTap: () => RouterHandler.navigate(
                  context,
                  AppRouterKeys.mushafReader,
                  routerType: RouterType.pushReplacementNamed,
                  extra: MushafReaderArgs(surahs: surah, index: i),
                ),
                trailing: Text(surah[i].arabicName, style: nameStyle),
                leading: CircleAvatar(
                  radius: 20.radius,
                  child: Text(
                    convertToArabic(surah[i].id.toString()),
                    style: numberStyle,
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
