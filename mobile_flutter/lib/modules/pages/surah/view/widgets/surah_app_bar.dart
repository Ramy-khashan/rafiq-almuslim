import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/components/favorite_button.dart';
import '../../../../../core/components/gradient_app_bar.dart';
import '../../../../../core/services/favorites/favorites.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_assets.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_enum.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../hifz/view/hifz_setup_sheet.dart';
import '../../controller/surah_cubit.dart';
import '../../../../../core/utils/functions/surah_title.dart';

/// Surah title, drawer / display-options actions and the "play surah" row.
class SurahAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SurahAppBar({
    super.key,
    required this.title,
    required this.onOpenDrawer,
  });

  final String title;
  final VoidCallback onOpenDrawer;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 56);

  /// Asks for the range and repetitions, then opens the memorization player.
  Future<void> _openHifz(BuildContext context) async {
    final cubit = SurahCubit.get(context);
    final ayahs = cubit.state.ayahs;
    if (ayahs.isEmpty) return;
    final settings = await showHifzSetupSheet(
      context,
      surahName: cubit.surahName,
      ayahCount: ayahs.length,
    );
    if (settings == null || !context.mounted) return;
    // One player at a time: the surah's own recitation stops.
    await cubit.disposeAudio();
    if (!context.mounted) return;
    RouterHandler.navigate(
      context,
      AppRouterKeys.hifz,
      extra: HifzArgs(
        surahNumber: cubit.surahNumber,
        surahName: cubit.surahName,
        ayahs: ayahs,
        settings: settings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = SurahCubit.get(context);
    final logo = 25.radius;
    return GradientAppBar(
      title: title,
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
      actions: [
        FavoriteButton(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.primaryDark,
          favorite: () => Favorite(
            kind: FavoriteKind.surah,
            key: '${cubit.surahNumber}',
            title: surahTitle(cubit.surahName),
            text: cubit.state.ayahs.isEmpty
                ? ''
                : cubit.state.ayahs.first.textAr,
            surah: cubit.surahNumber,
            ayah: 1,
          ),
        ),
        InkWell(
          customBorder: const CircleBorder(),
          onTap: onOpenDrawer,
          child: Padding(
            padding: EdgeInsets.all(5.radius),
            child: Image.asset(
              AppAssets.logo,
              width: logo,
              height: logo,
              cacheWidth: context.cacheExtent(logo),
            ),
          ),
        ),
        IconButton(
          tooltip: 'وضع الحفظ',
          onPressed: () => _openHifz(context),
          icon: Icon(
            PhosphorIconsRegular.repeat,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : AppColors.primaryDark,
          ),
        ),
        IconButton(
          tooltip: 'خيارات العرض',
          onPressed: () => cubit.setFontPanelVisible(true),
          icon: Icon(
            PhosphorIconsRegular.dotsThree,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : AppColors.primaryDark,
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size(double.infinity, 56),
        child: _PlaySurahRow(),
      ),
    );
  }
}

class _PlaySurahRow extends StatelessWidget {
  const _PlaySurahRow();

  @override
  Widget build(BuildContext context) {
    final cubit = SurahCubit.get(context);
    return BlocSelector<SurahCubit, SurahState, (bool, bool)>(
      selector: (s) => (s.isPlayingSurah, s.status == LoadStatus.success),
      builder: (context, v) {
        final (playing, ready) = v;
        return Row(
          children: [
            IconButton(
              tooltip: playing ? 'إيقاف' : 'تشغيل',
              onPressed: ready ? cubit.togglePlayback : null,
              icon: CircleAvatar(
                radius: 20.radius,
                backgroundColor: AppColors.secondary.withValues(alpha: 0.9),
                child: FaIcon(
                  playing ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
                  color: Colors.white,
                  size: 18.radius,
                ),
              ),
            ),
            Flexible(
              child: Text(
                "تشغيل السورة كاملة",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 18.fontSize),
              ),
            ),
            const Spacer(),
            if (ready) const _PositionChip(),
          ],
        );
      },
    );
  }
}

/// Where the reader is: the ayah at the top of the screen and its page.
class _PositionChip extends StatelessWidget {
  const _PositionChip();

  @override
  Widget build(BuildContext context) {
    final cubit = SurahCubit.get(context);
    String n(int v) => convertToArabic('$v');
    return ValueListenableBuilder<int>(
      valueListenable: cubit.visibleAyah,
      builder: (context, ayah, _) {
        final page = cubit.pageOf(ayah);
        return Container(
          margin: EdgeInsetsDirectional.only(end: 12.width),
          padding: EdgeInsets.symmetric(
            horizontal: 10.width,
            vertical: 4.height,
          ),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20.radius),
          ),
          child: Text(
            'آية ${n(ayah)}${page > 0 ? ' • صفحة ${n(page)}' : ''}',
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 14.fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}
