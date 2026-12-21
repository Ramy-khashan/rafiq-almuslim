import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../data/azkar_data.dart';
import '../../data/morning_evening_azkar.dart';
import '../../models/azkar_models.dart';
import '../../utils/constant/app_string.dart';
import '../../utils/functions/arabic_search.dart';
import '../../utils/functions/hive_init.dart';

/// A category whose title matched ([text] null) or one zikr inside it.
class AzkarSearchHit {
  const AzkarSearchHit({
    required this.categoryId,
    required this.categoryTitle,
    this.text,
  });

  final int categoryId;
  final String categoryTitle;
  final String? text;
}

/// Searches the azkar / dua category titles (always available) and the texts
/// of every category stored on the device.
class AzkarSearch {
  AzkarSearch._();

  static ({List<AzkarSearchHit> titles, List<AzkarSearchHit> texts}) run(
    ArabicSearch query, {
    int limit = 200,
  }) {
    final titles = <AzkarSearchHit>[];
    final texts = <AzkarSearchHit>[];
    if (query.isEmpty) return (titles: titles, texts: texts);
    final box = Hive.isBoxOpen(AppString.azkarHiveBox)
        ? Hive.box(AppString.azkarHiveBox)
        : null;
    for (final c in AzkarData.azkarData) {
      if (query.matches(c.title)) {
        titles.add(AzkarSearchHit(categoryId: c.id, categoryTitle: c.title));
      }
      if (box == null || texts.length >= limit) continue;
      final stored = HiveInit.readList<AzkarModel>(
        box,
        MorningEveningAzkar.sourceOf(c.id) - 1,
      );
      final items = stored == null
          ? const <AzkarModel>[]
          : MorningEveningAzkar.view(c.id, stored);
      for (final z in items) {
        final t = z.aRABICTEXT;
        if (t == null || !query.matches(t)) continue;
        texts.add(
          AzkarSearchHit(categoryId: c.id, categoryTitle: c.title, text: t),
        );
        if (texts.length >= limit) break;
      }
    }
    return (titles: titles, texts: texts);
  }

  /// How many of the categories have their texts on the device.
  static int storedCategories() {
    if (!Hive.isBoxOpen(AppString.azkarHiveBox)) return 0;
    return Hive.box(AppString.azkarHiveBox).length;
  }
}
