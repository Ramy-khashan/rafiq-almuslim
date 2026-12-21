import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/audio_player_cubit.dart';
import 'player_buttons.dart';

/// Back button, surah title / position and the mute toggle.
class PlayerHeader extends StatelessWidget {
  const PlayerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = AudioPlayerCubit.get(context);
    return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16.width,
            vertical: 12.height,
          ),
          child: Row(
            children: [
              PlayerCircleButton(
                icon: PhosphorIconsRegular.caretLeft,
                tooltip: 'رجوع',
                // Playback continues; the home mini player controls it.
                onTap: () => RouterHandler.pop(context),
              ),
              SizedBox(width: 8.width),
              Expanded(
                child: BlocSelector<AudioPlayerCubit, AudioPlayerState, int>(
                  selector: (s) => s.index,
                  builder: (context, index) {
                    final s = cubit.state;
                    return Column(
                      children: [
                        Text(
                          'سورة ${s.surahs[index].name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.playerTitle(
                            context,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${index + 1} / ${s.surahs.length}',
                          style: AppTextStyles.playerCounter(
                            context,

                            color: Colors.white60,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SizedBox(width: 8.width),
              BlocSelector<AudioPlayerCubit, AudioPlayerState, bool>(
                selector: (s) => s.muted,
                builder: (context, muted) => PlayerCircleButton(
                  faIcon: muted
                      ? FontAwesomeIcons.volumeOff
                      : FontAwesomeIcons.volumeHigh,
                  tooltip: muted ? 'تشغيل الصوت' : 'كتم الصوت',
                  onTap: cubit.toggleMute,
                ),
              ),
            ],
          ),
        )
        .animate()
        .fade(duration: 500.ms)
        .slideY(begin: -0.2, end: 0, duration: 500.ms);
  }
}
