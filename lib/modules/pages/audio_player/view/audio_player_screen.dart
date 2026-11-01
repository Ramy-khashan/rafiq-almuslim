import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/loading_item.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/audio_player_cubit.dart';
import 'widgets/album_art.dart';
import 'widgets/player_controls_card.dart';
import 'widgets/player_header.dart';

class AudioPlayerScreen extends StatelessWidget {
  const AudioPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTheme;
    final scaffold = context.palette.scaffold;
    return Scaffold(
      backgroundColor: scaffold,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? [const Color(0xFF022324), const Color(0xFF033F40), scaffold]
                : const [
                    Color(0xFF033F40),
                    Color(0xFF045C5D),
                    Color(0xFFF5F0EB),
                  ],
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
            buildWhen: (p, c) => p.isReady != c.isReady,
            builder: (context, state) {
              if (!state.isReady) return const LoadingItem();
              return context.isLandscape
                  ? const _LandscapeLayout()
                  : const _PortraitLayout();
            },
          ),
        ),
      ),
    );
  }
}

class _PortraitLayout extends StatelessWidget {
  const _PortraitLayout();

  @override
  Widget build(BuildContext context) {
    return ResponsiveCenter(
      maxWidth: 560,
      child: Column(
        children: [
          const PlayerHeader(),
          const Expanded(child: Center(child: AlbumArt())),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.width),
            child: const PlayerControlsCard(),
          ),
          SizedBox(height: 30.height),
        ],
      ),
    );
  }
}

class _LandscapeLayout extends StatelessWidget {
  const _LandscapeLayout();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const PlayerHeader(),
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              16.width,
              0,
              16.width,
              12.height,
            ),
            child: Row(
              children: [
                const Expanded(child: Center(child: AlbumArt())),
                SizedBox(width: 16.width),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: const SingleChildScrollView(
                        child: PlayerControlsCard(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
