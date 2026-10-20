import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Resolves the on-device directories for downloaded content. Call [init]
/// once at startup so lookups elsewhere can stay synchronous.
class AppStorage {
  AppStorage._();

  static Directory? _root;

  static Future<void> init() async {
    _root ??= await getApplicationDocumentsDirectory();
  }

  static Directory get root {
    final r = _root;
    if (r == null) {
      throw StateError('AppStorage.init() has not been called');
    }
    return r;
  }

  /// QPC V2 page fonts (`p<n>.ttf`).
  static Directory get mushafDir => Directory('${root.path}/mushaf_fonts');
  static Directory get audioDir => Directory('${root.path}/audio');

  /// Total size in bytes of all files below [dir] (0 when it doesn't exist).
  static int dirSize(Directory dir) {
    if (!dir.existsSync()) return 0;
    var total = 0;
    try {
      for (final e in dir.listSync(recursive: true, followLinks: false)) {
        if (e is File) total += e.lengthSync();
      }
    } catch (_) {}
    return total;
  }

  /// Human readable size in Arabic, e.g. "٣٫٢ م.ب".
  static String formatBytes(int bytes) {
    String s;
    if (bytes < 1024) {
      s = '$bytes بايت';
    } else if (bytes < 1024 * 1024) {
      s = '${(bytes / 1024).toStringAsFixed(0)} ك.ب';
    } else if (bytes < 1024 * 1024 * 1024) {
      s = '${(bytes / (1024 * 1024)).toStringAsFixed(1)} م.ب';
    } else {
      s = '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} ج.ب';
    }
    const west = '0123456789';
    const east = '٠١٢٣٤٥٦٧٨٩';
    final b = StringBuffer();
    for (final c in s.split('')) {
      final i = west.indexOf(c);
      b.write(i >= 0 ? east[i] : (c == '.' ? '٫' : c));
    }
    return b.toString();
  }
}
