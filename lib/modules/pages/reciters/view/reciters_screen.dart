import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/reciters_cubit.dart';
import 'widgets/reciter_card.dart';

/// Reciters; tapping one expands its recitations (moshafs). Each card only
/// rebuilds when its own expanded state changes.
class RecitersScreen extends StatelessWidget {
  const RecitersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = RecitersCubit.get(context);
    final reciters = cubit.reciters;
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: 'القرآن الكريم',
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
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: context.contentPadding(top: 14.height, bottom: 40.height),
        itemCount: reciters.length,
        itemBuilder: (context, index) {
          final reciter = reciters[index];
          return BlocSelector<RecitersCubit, RecitersState, bool>(
            selector: (s) => s.expandedIndex == index,
            builder: (context, expanded) => ReciterCard(
              index: index,
              name: reciter.name ?? '',
              isExpanded: expanded,
              moshafList: reciter.moshaf ?? const [],
              onHeaderTap: () => cubit.toggle(index),
              onMoshafTap: (i) => RouterHandler.navigate(
                context,
                AppRouterKeys.reciterSurahs,
                extra: ReciterSurahsArgs(reciter: reciter, moshafIndex: i),
              ),
            ),
          );
        },
      ),
    );
  }
}
