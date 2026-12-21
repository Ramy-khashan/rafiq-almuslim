import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/core/utils/constant/app_colors.dart';

import '../../../../core/components/error_retry_view.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/pack_download_button.dart';
import '../../../../core/components/loading_item.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/repository/azkar/azkar_audio_repository.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../../../core/utils/functions/service_locator.dart';
import '../controller/azkar_details_cubit.dart';
import 'widgets/azkar_pager.dart';
import 'widgets/english_toggle.dart';

/// One azkar category. Its [AzkarDetailsCubit] is provided by the route.
class AzkarDetailsScreen extends StatelessWidget {
  const AzkarDetailsScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final cubit = AzkarDetailsCubit.get(context);
    final audio = sl<AzkarAudioRepository>();
    final audioKey = AzkarAudioRepository.categoryKey(cubit.id);
    return BlocListener<AzkarDetailsCubit, AzkarDetailsState>(
      listenWhen: (p, c) => p.audioErrorStamp != c.audioErrorStamp,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر تشغيل الصوت، تحقق من اتصالك بالإنترنت'),
        ),
      ),
      child: Scaffold(
        backgroundColor: context.palette.scaffold,
        appBar: GradientAppBar(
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
            // Saves this category's recordings for offline listening.
            PackDownloadButton(
              progress: audio.progressFor(audioKey),
              onDownload: () => audio.download(audioKey),
              onCancel: () => audio.cancel(audioKey),
              downloadTooltip: 'تحميل صوت الأذكار للاستماع بدون إنترنت',
              startedMessage: 'بدأ تحميل صوت $title',
            ),
          ],
          bottom: const PreferredSize(
            preferredSize: Size(double.infinity, 40),
            child: EnglishToggle(),
          ),
        ),
        body: BlocBuilder<AzkarDetailsCubit, AzkarDetailsState>(
          buildWhen: (p, c) => p.status != c.status,
          builder: (context, state) => switch (state.status) {
            LoadStatus.loading => const LoadingItem(),
            LoadStatus.failure => ErrorRetryView(
              message: 'تعذّر تحميل البيانات\nتحقق من اتصالك بالإنترنت',
              onRetry: cubit.load,
            ),
            LoadStatus.success => const AzkarPager(),
          },
        ),
      ),
    );
  }
}
