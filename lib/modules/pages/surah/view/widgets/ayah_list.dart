import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/share/share_sheet.dart';
import '../../../../../core/services/share/share_content.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/surah_cubit.dart';
import 'ayah_card.dart';

/// The ayahs, in a centred reading column on large screens. Rebuilds only
/// when the ayahs or the display options change (not on playback changes).
class AyahList extends StatelessWidget {
  const AyahList({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = SurahCubit.get(context);
    return BlocBuilder<SurahCubit, SurahState>(
      buildWhen: (p, c) =>
          p.ayahs != c.ayahs ||
          p.fontSize != c.fontSize ||
          p.showEnglish != c.showEnglish ||
          p.showTafseer != c.showTafseer,
      builder: (context, state) {
        final options = AyahDisplayOptions(
          fontSize: state.fontSize.fontSize,
          showEnglish: state.showEnglish,
          showTafseer: state.showTafseer,
        );
        return ListView.builder(
          padding: context.contentPadding(top: 10.height, bottom: 16.height),
          itemCount: state.ayahs.length,
          itemBuilder: (context, index) => AyahCard(
            index: index,
            ayah: state.ayahs[index],
            options: options,
            onPlay: () => cubit.playAyah(index),
            onShare: () => showShareSheet(
              context,
              ShareContent.ayah(
                text: state.ayahs[index].textAr,
                surahName: cubit.surahName,
                ayahNumber: index + 1,
              ),
            ),
          ),
        );
      },
    );
  }
}
