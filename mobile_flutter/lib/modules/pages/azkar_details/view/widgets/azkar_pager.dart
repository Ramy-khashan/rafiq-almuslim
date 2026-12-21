import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/arrow_moving.dart';
import '../../controller/azkar_details_cubit.dart';
import 'zikr_page.dart';

/// Swipeable pages with previous / next buttons.
class AzkarPager extends StatefulWidget {
  const AzkarPager({super.key});

  @override
  State<AzkarPager> createState() => _AzkarPagerState();
}

class _AzkarPagerState extends State<AzkarPager> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(bool next) {
    const d = Duration(milliseconds: 400);
    next
        ? _controller.nextPage(duration: d, curve: Curves.easeInOut)
        : _controller.previousPage(duration: d, curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = AzkarDetailsCubit.get(context);
    final count = cubit.state.azkar.length;
    return Stack(
      children: [
        PageView.builder(
          controller: _controller,
          physics: const BouncingScrollPhysics(),
          onPageChanged: cubit.onPageChanged,
          itemCount: count,
          itemBuilder: (context, index) => ZikrPage(index: index),
        ),
        BlocSelector<AzkarDetailsCubit, AzkarDetailsState, int>(
          selector: (s) => s.pageIndex,
          builder: (context, page) => Stack(
            children: [
              ArrowMovingItem(
                visible: page + 1 < count,
                isPrevious: false,
                onTap: () => _go(true),
              ),
              ArrowMovingItem(
                visible: page != 0,
                isPrevious: true,
                onTap: () => _go(false),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
