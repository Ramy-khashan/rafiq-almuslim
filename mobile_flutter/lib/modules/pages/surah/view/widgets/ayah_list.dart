import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../../core/components/share/share_sheet.dart';
import '../../../../../core/services/share/share_content.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/surah_cubit.dart';
import 'ayah_card.dart';

/// The ayahs, in a centred reading column on large screens. Rebuilds only
/// when the ayahs or the display options change (not on playback changes).
///
/// Opens at [SurahCubit.startAyah] and reports the ayah at the top of the
/// screen, so reading continues there next time.
class AyahList extends StatefulWidget {
  const AyahList({super.key});

  @override
  State<AyahList> createState() => _AyahListState();
}

class _AyahListState extends State<AyahList> {
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  late final SurahCubit _cubit = SurahCubit.get(context);

  @override
  void initState() {
    super.initState();
    _positions.itemPositions.addListener(_onScroll);
    if (_cubit.resumed && _cubit.startAyah > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _announceResume());
    }
  }

  ScaffoldMessengerState? _messenger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onScroll);
    // The "continued from ayah" message belongs to this screen only.
    _messenger?.hideCurrentSnackBar();
    super.dispose();
  }

  void _onScroll() {
    final visible = _positions.itemPositions.value.where(
      (p) => p.itemTrailingEdge > 0.08,
    );
    if (visible.isEmpty) return;
    final top = visible.reduce((a, b) => a.index < b.index ? a : b);
    _cubit.onVisibleAyah(top.index + 1);
  }

  void _announceResume() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          'تابعت من حيث توقفت: آية ${convertToArabic('${_cubit.startAyah}')}',
        ),
        action: SnackBarAction(
          label: 'من البداية',
          onPressed: () {
            if (_scroll.isAttached) _scroll.jumpTo(index: 0);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
        final count = state.ayahs.length;
        return ScrollablePositionedList.builder(
          itemScrollController: _scroll,
          itemPositionsListener: _positions,
          initialScrollIndex: (_cubit.startAyah - 1).clamp(0, count - 1),
          padding: context
              .contentPadding(top: 10.height, bottom: 16.height)
              .resolve(Directionality.of(context)),
          itemCount: count,
          itemBuilder: (context, index) => AyahCard(
            index: index,
            ayah: state.ayahs[index],
            options: options,
            onPlay: () => _cubit.playAyah(index),
            onShare: () => showShareSheet(
              context,
              ShareContent.ayah(
                text: state.ayahs[index].textAr,
                surahName: _cubit.surahName,
                ayahNumber: index + 1,
              ),
            ),
          ),
        );
      },
    );
  }
}
