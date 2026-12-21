import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/surah_download_button.dart';
import '../../../../../core/models/audio_models.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/audio_player_cubit.dart';
import 'player_buttons.dart';

/// Progress bar, transport controls, speed / download row and errors.
/// Each part listens only to what it shows.
class PlayerControlsCard extends StatelessWidget {
  const PlayerControlsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = AudioPlayerCubit.get(context);
    final dark = context.isDarkTheme;
    final skipSize = 32.radius;
    return Container(
          decoration: BoxDecoration(
            color: context.palette.card,
            borderRadius: BorderRadius.circular(28.radius),
            border: dark
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.12))
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.2 : 0.1),
                blurRadius: 24,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          padding: EdgeInsets.all(24.width),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const RepaintBoundary(child: _Progress()),
              SizedBox(height: 20.height),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'السورة التالية',
                    onPressed: () => cubit.changeSurah(true),
                    icon: const Icon(PhosphorIconsFill.skipForward),
                    iconSize: skipSize,
                    color: context.palette.text,
                  ),

                  ValueListenableBuilder<ButtonState>(
                    valueListenable: cubit.buttonNotifier,
                    builder: (_, value, _) => MainPlayButton(
                      state: value,
                      onPlay: cubit.play,
                      onPause: cubit.pause,
                    ),
                  ),
                  IconButton(
                    tooltip: 'السورة السابقة',
                    onPressed: () => cubit.changeSurah(false),
                    icon: const Icon(PhosphorIconsFill.skipBack),
                    iconSize: skipSize,
                    color: context.palette.text,
                  ),
                ],
              ),
              SizedBox(height: 12.height),
              const _SpeedAndDownloadRow(),
              const _ErrorText(),
            ],
          ),
        )
        .animate()
        .fade(duration: 500.ms, delay: 200.ms)
        .slideY(begin: 0.2, end: 0, duration: 500.ms, delay: 200.ms);
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    final cubit = AudioPlayerCubit.get(context);
    final labelStyle = AppTextStyles.bodySmall(
      context,
      color: context.palette.textSub,
    );
    return ValueListenableBuilder<ProgressBarState>(
      valueListenable: cubit.progressNotifier,
      builder: (_, value, _) => ProgressBar(
        progress: value.current,
        buffered: value.buffered,
        total: value.total,
        baseBarColor: Colors.grey.shade200,
        bufferedBarColor: AppColors.primary.withValues(alpha: 0.2),
        thumbColor: AppColors.primary,
        progressBarColor: AppColors.primary,
        thumbRadius: 8.radius,
        barHeight: 5.height,
        timeLabelTextStyle: labelStyle,
        onSeek: cubit.seek,
      ),
    );
  }
}

class _SpeedAndDownloadRow extends StatelessWidget {
  const _SpeedAndDownloadRow();

  @override
  Widget build(BuildContext context) {
    final cubit = AudioPlayerCubit.get(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BlocSelector<AudioPlayerCubit, AudioPlayerState, double>(
          selector: (s) => s.speed,
          builder: (context, speed) => TextButton.icon(
            onPressed: cubit.cycleSpeed,
            icon: Icon(
              PhosphorIconsRegular.gauge,
              color: AppColors.primary,
              size: 22.radius,
            ),
            label: Text(
              'السرعة ${speed}x',
              style: AppTextStyles.bodySmall(context, color: AppColors.primary),
            ),
          ),
        ),
        BlocSelector<AudioPlayerCubit, AudioPlayerState, int>(
          selector: (s) => s.index,
          builder: (context, _) {
            final t = cubit.downloadTarget;
            if (t == null) return const SizedBox.shrink();
            return SurahDownloadButton(
              key: ValueKey(t.fileName),
              reciterId: t.reciterId,
              moshafId: t.moshafId,
              server: t.server,
              fileName: t.fileName,
              color: AppColors.primary,
            );
          },
        ),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AudioPlayerCubit, AudioPlayerState, String?>(
      selector: (s) => s.errorMessage,
      builder: (context, error) => error == null
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.only(top: 8.height),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall(context, color: AppColors.error),
              ),
            ),
    );
  }
}
