import 'package:flutter/services.dart';

import '../../repository/mushaf/mushaf_page_repository.dart';
import '../../utils/functions/service_locator.dart';

/// QPC V2 page fonts: every mushaf page has its own font (`qcf_p<n>`).
/// Pages 1-2 are bundled app fonts; the others are downloaded through
/// [MushafPageRepository] and registered with [FontLoader] on first use.
class MushafFonts {
  MushafFonts._();

  static String family(int page) => 'qcf_p$page';

  static final Map<int, Future<String>> _loaded = {};

  /// Ensures the font of [page] is available and returns its family.
  /// Throws when the download fails (a later call retries).
  static Future<String> load(int page) {
    if (page <= MushafPageRepository.bundledPages) {
      return Future.value(family(page));
    }
    return _loaded.putIfAbsent(page, () async {
      try {
        final file = await sl<MushafPageRepository>().getPage(page);
        final bytes = await file.readAsBytes();
        final loader = FontLoader(family(page))
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
        return family(page);
      } catch (_) {
        _loaded.remove(page);
        rethrow;
      }
    });
  }

  /// Registers [page]'s font only when it is already on disk (never
  /// downloads), so swiping to it is instant.
  static void warm(int page) {
    if (page < 1 || page > MushafPageRepository.pageCount) return;
    if (page <= MushafPageRepository.bundledPages ||
        _loaded.containsKey(page)) {
      return;
    }
    if (sl<MushafPageRepository>().localFile(page) == null) return;
    load(page).ignore();
  }
}
