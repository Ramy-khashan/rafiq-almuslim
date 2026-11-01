import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/components/loading_item.dart';
import '../../../../core/models/audio_models.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/audio_download/audio_download_repository.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../../audio_player/controller/audio_player_cubit.dart';
import '../controller/reciter_surahs_cubit.dart';
import 'widgets/recitation_download_card.dart';
import 'widgets/reciter_surah_tile.dart';

class ReciterSurahsScreen extends StatelessWidget {
  const ReciterSurahsScreen({
    super.key,
    required this.quranAudioModel,
    required this.moshafIndex,
  });

  final QuranAudioModel quranAudioModel;
  final int moshafIndex;

  Moshaf get _moshaf => quranAudioModel.moshaf![moshafIndex];

  @override
  Widget build(BuildContext context) {
    final moshaf = _moshaf;
    final canDownload =
        quranAudioModel.id != null &&
        moshaf.id != null &&
        moshaf.server != null;
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        titleWidget: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${quranAudioModel.name}\n',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : AppColors.primaryDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 18.fontSize,
                  fontFamily: AppFonts.kitab,
                ),
              ),
              TextSpan(
                text: '( ${moshaf.name} )',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : AppColors.primaryDark,
                  fontWeight: FontWeight.w500,
                  fontSize: 12.fontSize,
                  fontFamily: AppFonts.kitab,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leadingIconColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : AppColors.primaryDark,
      ),
      body: BlocBuilder<ReciterSurahsCubit, ReciterSurahsState>(
        builder: (context, state) {
          final surahs = state.surahs;
          if (surahs.isEmpty) return const LoadingItem();
          ReciterSurahTile tile(int index, {bool animated = true}) =>
              ReciterSurahTile(
                index: index,
                surah: surahs[index],
                animated: animated,
                download: canDownload
                    ? (
                        reciterId: quranAudioModel.id!,
                        moshafId: moshaf.id!,
                        server: moshaf.server!,
                      )
                    : null,
                onTap: () {
                  AudioPlayerCubit.get(context).open(
                    AudioPlayerArgs(
                      index: index,
                      serverLink: moshaf.server!,
                      surahs: surahs,
                      reciterId: quranAudioModel.id,
                      moshafId: moshaf.id,
                      reciterName: quranAudioModel.name,
                    ),
                  );
                  RouterHandler.navigate(context, AppRouterKeys.audioPlayer);
                },
              );
          final list = ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: context.contentPadding(top: 4.height, bottom: 30.height),
            itemCount: surahs.length,
            prototypeItem: tile(0, animated: false),
            itemBuilder: (context, index) => tile(index),
          );
          if (!canDownload) return list;
          return Column(
            children: [
              Padding(
                padding: context.contentPadding(top: 14.height),
                child: RecitationDownloadCard(
                  info: RecitationInfo(
                    reciterId: quranAudioModel.id!,
                    moshafId: moshaf.id!,
                    reciterName: quranAudioModel.name ?? '',
                    moshafName: moshaf.name ?? '',
                    server: moshaf.server!,
                    surahs: surahs,
                  ),
                ),
              ),
              Expanded(child: list),
            ],
          );
        },
      ),
    );
  }
}
