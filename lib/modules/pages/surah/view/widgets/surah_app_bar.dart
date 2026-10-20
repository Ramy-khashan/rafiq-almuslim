import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/components/gradient_app_bar.dart';
import '../../../../../core/utils/constant/app_assets.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_enum.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/surah_cubit.dart';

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
          tooltip: 'خيارات العرض',
          onPressed: () => cubit.setFontPanelVisible(true),
          icon: Icon(
            Icons.linear_scale_outlined,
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
      selector: (s) => (s.isPlaying, s.status == LoadStatus.success),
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
                style: TextStyle(
                  fontSize: 18.fontSize,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
