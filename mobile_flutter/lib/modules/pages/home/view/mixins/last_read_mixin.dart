import 'package:flutter/widgets.dart';

import '../../../../../config/routing/app_router_keys.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/models/route_args.dart';
import '../../../../../core/repository/package_handler/router_handler.dart';
import '../../../../../core/utils/constant/storage_key.dart';
import '../../../../../core/utils/functions/shared_preferance_utils.dart';

/// Last-read mushaf position: reads it and reopens the reader there,
/// refreshing the owning widget when the reader is closed.
mixin LastReadMixin<T extends StatefulWidget> on State<T> {
  /// Absolute mushaf page (1-604) last shown, or 0 when nothing was read.
  int get lastReadPage => PreferenceUtils.getInt(StorageKey.lastReadPage);

  Future<void> openLastRead() async {
    final page = lastReadPage;
    final surahs = await FullQuranModelLoader.loadAll();
    if (!mounted) return;
    final saved = PreferenceUtils.getInt(StorageKey.lastReadSurahIndex, -1);
    final args = saved >= 0 && saved < surahs.length
        ? MushafReaderArgs(surahs: surahs, index: saved, initialPage: page)
        : MushafReaderArgs.atPage(surahs, page);
    await RouterHandler.navigate<void>(
      context,
      AppRouterKeys.mushafReader,
      extra: args,
    );
    if (mounted) setState(() {});
  }
}
