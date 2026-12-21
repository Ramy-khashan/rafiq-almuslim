import 'package:flutter/material.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/models/route_args.dart';
import '../../../../core/repository/package_handler/router_handler.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../controller/mushaf_reader_cubit.dart';
import 'widgets/mushaf_app_bar.dart';
import 'widgets/mushaf_drawer.dart';
import 'widgets/mushaf_page.dart';
import 'widgets/wird_done_bar.dart';

/// Mushaf page reader. Its [MushafReaderCubit] is provided by the route.
class MushafReaderScreen extends StatefulWidget {
  final List<FullQuranModel> surah;
  final int index;

  /// Reading the daily wird: shows [WirdDoneBar].
  final bool wird;

  const MushafReaderScreen({
    super.key,
    required this.surah,
    required this.index,
    this.wird = false,
  });

  /// Opens the reader at [page], picking the surah that starts on / contains it.
  static Future<void> openAtPage(
    BuildContext context,
    List<FullQuranModel> surahs,
    int page, {
    bool replace = false,
  }) async {
    await RouterHandler.navigate<void>(
      context,
      AppRouterKeys.mushafReader,
      routerType: replace
          ? RouterType.pushReplacementNamed
          : RouterType.pushName,
      extra: MushafReaderArgs.atPage(surahs, page),
    );
  }

  @override
  State<MushafReaderScreen> createState() => _MushafReaderScreenState();
}

class _MushafReaderScreenState extends State<MushafReaderScreen> {
  late final MushafReaderCubit _cubit = MushafReaderCubit.get(context);
  late final PageController _controller = PageController(
    initialPage: _cubit.initialOffset,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final first = _cubit.firstPage;
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      endDrawer: SurahDrawer(surah: widget.surah, index: widget.index),
      appBar: MushafAppBar(surahs: widget.surah, index: widget.index),
      bottomNavigationBar: widget.wird ? const WirdDoneBar() : null,
      body: SafeArea(
        child: ColoredBox(
          color: context.isDarkTheme
              ? Colors.transparent
              : Colors.amber.withValues(alpha: 0.1),
          // The ambient Directionality is RTL (Arabic locale), so the
          // PageView is already reversed: swipe right-to-left = next page.
          child: PageView.builder(
            controller: _controller,
            onPageChanged: _cubit.onPageChanged,
            itemCount: _cubit.pageCount,
            itemBuilder: (context, i) =>
                MushafPage(page: first + i, surahs: widget.surah),
          ),
        ),
      ),
    );
  }
}
