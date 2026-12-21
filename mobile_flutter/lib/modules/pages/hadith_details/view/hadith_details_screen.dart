import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/core/utils/constant/app_colors.dart';

import '../../../../core/components/error_retry_view.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/loading_item.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../../../../core/utils/constant/app_text_styles.dart';
import '../controller/hadith_details_cubit.dart';
import 'widgets/hadith_pager.dart';

/// Hadiths of one book. Its [HadithDetailsCubit] is provided by the route.
class HadithDetailsScreen extends StatelessWidget {
  const HadithDetailsScreen({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final cubit = HadithDetailsCubit.get(context);
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: name,
        titleStyle: AppTextStyles.headlineLarge(
          context,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.primaryDark,
        ),
        leadingIconColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : AppColors.primaryDark,
      ),
      body: BlocBuilder<HadithDetailsCubit, HadithDetailsState>(
        buildWhen: (p, c) => p.status != c.status,
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading => const LoadingItem(),
          LoadStatus.failure => ErrorRetryView(
            icon: PhosphorIconsRegular.warningCircle,
            message: 'تعذّر تحميل الأحاديث\nحاول مرة أخرى لاحقاً',
            onRetry: cubit.loadFirstPage,
          ),
          LoadStatus.success => const HadithPager(),
        },
      ),
    );
  }
}
