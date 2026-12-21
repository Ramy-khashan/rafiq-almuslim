import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/loading_item.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/mushaf_index_cubit.dart';

/// Surah index of the mushaf reader. Its cubit is provided by the route.
class MushafIndexScreen extends StatelessWidget {
  const MushafIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: "القرآن الكريم",
        leadingIconColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : AppColors.primaryDark,
        titleStyle: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.primaryDark,
          fontWeight: FontWeight.w500,
          fontSize: 25.fontSize,
          letterSpacing: 1.2,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: BlocBuilder<MushafIndexCubit, MushafIndexState>(
        builder: (context, state) {
          final surahs = state.surahs;
          if (surahs.isEmpty) return const LoadingItem();
          return ListView.separated(
            padding: context.contentPadding(bottom: 24.height),
            itemCount: surahs.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => _MushafSurahTile(
              surah: surahs[index],
              onTap: () => RouterHandler.navigate(
                context,
                AppRouterKeys.mushafReader,
                extra: MushafReaderArgs(surahs: surahs, index: index),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MushafSurahTile extends StatelessWidget {
  const _MushafSurahTile({required this.surah, required this.onTap});

  final FullQuranModel surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final icon = 30.radius;
    return ListTile(
      onTap: onTap,
      leading: Image.asset(
        surah.revelationPlace == "makkah"
            ? "assets/images/meccan.png"
            : "assets/images/medinan.png",
        width: icon,
        height: icon,
        cacheWidth: context.cacheExtent(icon),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            surah.arabicName,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 20.fontSize,
              fontFamily: AppFonts.kitab,
              color: palette.text,
            ),
          ),
          Text(
            surah.name,
            textAlign: TextAlign.left,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 20.fontSize,
              fontFamily: AppFonts.head,
              color: palette.textSub,
            ),
          ),
        ],
      ),
    );
  }
}
