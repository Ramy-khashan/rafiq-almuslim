import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/models/audio_models.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/audio_player_cubit.dart';

/// Compact bar for the recitation playing in the background: surah, reciter,
/// progress, play / pause, next and close. Tapping it opens the full player.
/// Renders nothing while no recitation is loaded.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      buildWhen: (p, c) =>
          p.isReady != c.isReady ||
          p.index != c.index ||
          p.reciterName != c.reciterName,
      builder: (context, state) {
        if (!state.isReady) return const SizedBox.shrink();
        return _MiniPlayerBar(state: state)
            .animate()
            .fade(duration: 300.ms)
            .slideY(begin: 0.3, end: 0, duration: 300.ms);
      },
    );
  }
}

class _MiniPlayerBar extends StatelessWidget {
  const _MiniPlayerBar({required this.state});

  final AudioPlayerState state;

  @override
  Widget build(BuildContext context) {
    final cubit = AudioPlayerCubit.get(context);
    final dark = context.isDarkTheme;
    final hasNext = state.index < state.surahs.length - 1;
    final radius = BorderRadius.circular(20.radius);
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560.width),
        child: Container(
          margin: EdgeInsetsDirectional.fromSTEB(
            16.width,
            0,
            16.width,
            8.height,
          ),
          decoration: BoxDecoration(
            color: dark ? AppColors.cardDark : Colors.white,
            borderRadius: radius,
            border: dark
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.15))
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.3 : 0.12),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: () =>
                  RouterHandler.navigate(context, AppRouterKeys.audioPlayer),
              child: ClipRRect(
                borderRadius: radius,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        10.width,
                        8.height,
                        4.width,
                        8.height,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40.radius,
                            height: 40.radius,
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              PhosphorIconsRegular.headphones,
                              color: Colors.white,
                              size: 20.radius,
                            ),
                          ),
                          SizedBox(width: 10.width),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'سورة ${state.surah.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleSmall(
                                    context,
                                    color: context.palette.text,
                                  ),
                                ),
                                Text(
                                  [
                                    if (state.reciterName != null)
                                      state.reciterName!,
                                    '${state.index + 1} / ${state.surahs.length}',
                                  ].join(' • '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySmall(
                                    context,
                                    color: context.palette.textSub,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ValueListenableBuilder<ButtonState>(
                            valueListenable: cubit.buttonNotifier,
                            builder: (_, value, _) => switch (value) {
                              ButtonState.loading => Padding(
                                padding: EdgeInsets.all(12.radius),
                                child: SizedBox.square(
                                  dimension: 22.radius,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              ButtonState.playing => IconButton(
                                tooltip: 'إيقاف مؤقت',
                                onPressed: cubit.pause,
                                icon: const Icon(PhosphorIconsFill.pause),
                                iconSize: 30.radius,
                                color: AppColors.primary,
                              ),
                              ButtonState.paused => IconButton(
                                tooltip: 'تشغيل',
                                onPressed: cubit.play,
                                icon: const Icon(PhosphorIconsFill.play),
                                iconSize: 30.radius,
                                color: AppColors.primary,
                              ),
                            },
                          ),
                          IconButton(
                            tooltip: 'السورة التالية',
                            onPressed: hasNext
                                ? () => cubit.changeSurah(true)
                                : null,
                            icon: const Icon(PhosphorIconsFill.skipForward),
                            iconSize: 26.radius,
                            color: context.palette.text,
                          ),
                          IconButton(
                            tooltip: 'إغلاق',
                            onPressed: cubit.release,
                            icon: const Icon(PhosphorIconsRegular.x),
                            iconSize: 22.radius,
                            color: context.palette.textSub,
                          ),
                        ],
                      ),
                    ),
                    RepaintBoundary(
                      child: ValueListenableBuilder<ProgressBarState>(
                        valueListenable: cubit.progressNotifier,
                        builder: (_, p, _) {
                          final total = p.total.inMilliseconds;
                          return LinearProgressIndicator(
                            value: total == 0
                                ? 0
                                : (p.current.inMilliseconds / total).clamp(
                                    0.0,
                                    1.0,
                                  ),
                            minHeight: 3,
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.12,
                            ),
                            color: AppColors.primary,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
