import 'package:flutter/widgets.dart';

import '../../../../../core/models/download_models.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';

/// Follows a pack's [PackProgress] notifier for a tile.
///
/// Rebuilds the tile on each update, describes the status in Arabic and
/// caches the asynchronous on-disk size (re-read only when the pack becomes
/// fully downloaded, not on every rebuild).
mixin PackProgressMixin<T extends StatefulWidget> on State<T> {
  /// The notifier to follow.
  ValueNotifier<PackProgress> get progressNotifier;

  /// Size lookup for packs whose size is only known asynchronously.
  Future<int> Function()? get asyncSizeLookup;

  PackProgress get progress => progressNotifier.value;

  Future<int>? asyncSize;
  bool _wasDone = false;
  ValueNotifier<PackProgress>? _subscribed;

  void _subscribe() {
    final next = progressNotifier;
    if (identical(next, _subscribed)) return;
    _subscribed?.removeListener(_onProgress);
    _subscribed = next..addListener(_onProgress);
  }

  @override
  void initState() {
    super.initState();
    _subscribe();
    _syncSize();
  }

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _subscribe();
  }

  @override
  void dispose() {
    _subscribed?.removeListener(_onProgress);
    super.dispose();
  }

  void _onProgress() {
    if (!mounted) return;
    setState(_syncSize);
  }

  void _syncSize() {
    final done = progress.isDone;
    if (done && !_wasDone) asyncSize = asyncSizeLookup?.call();
    if (!done) asyncSize = null;
    _wasDone = done;
  }

  String get statusText {
    final p = progress;
    switch (p.status) {
      case PackStatus.running:
        final f = p.fraction;
        return f == null
            ? 'جارٍ التحميل...'
            : 'جارٍ التحميل ${convertToArabic((f * 100).floor().toString())}٪';
      case PackStatus.done:
        return 'تم التحميل';
      case PackStatus.error:
        return p.message ?? 'تعذّر التحميل';
      case PackStatus.idle:
        if (p.done > 0 && p.total > 0) {
          return 'تحميل جزئي (${convertToArabic(p.done.toString())}/${convertToArabic(p.total.toString())})';
        }
        return 'غير محمّل';
    }
  }
}
