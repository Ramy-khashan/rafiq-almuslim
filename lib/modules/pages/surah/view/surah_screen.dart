import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/error_retry_view.dart';
import '../../../../core/components/loading_item.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../controller/surah_cubit.dart';
import 'widgets/ayah_list.dart';
import 'widgets/change_font_size.dart';
import 'widgets/surah_app_bar.dart';
import 'widgets/surah_drawer.dart';

/// Text reader for one surah. Its [SurahCubit] is provided by the route.
class SurahScreen extends StatefulWidget {
  const SurahScreen({super.key, required this.surah, required this.index});

  final List<QuranSurahModel> surah;
  final int index;

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final cubit = SurahCubit.get(context);
    return BlocListener<SurahCubit, SurahState>(
      listenWhen: (p, c) => p.audioErrorStamp != c.audioErrorStamp,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر تشغيل الصوت، تحقق من اتصالك بالإنترنت'),
        ),
      ),
      child: GestureDetector(
        onTap: () => cubit.setFontPanelVisible(false),
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: context.palette.scaffold,
          endDrawer: SurahDrawer(surah: widget.surah, index: widget.index),
          appBar: SurahAppBar(
            title: widget.surah[widget.index].nameAr,
            onOpenDrawer: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          body: BlocBuilder<SurahCubit, SurahState>(
            buildWhen: (p, c) => p.status != c.status,
            builder: (context, state) => switch (state.status) {
              LoadStatus.loading => const LoadingItem(),
              LoadStatus.failure => ErrorRetryView(
                message: 'تعذّر تحميل السورة\nتحقق من اتصالك بالإنترنت',
                onRetry: cubit.load,
              ),
              LoadStatus.success => const Stack(
                children: [AyahList(), ChangeFontShape()],
              ),
            },
          ),
        ),
      ),
    );
  }
}
