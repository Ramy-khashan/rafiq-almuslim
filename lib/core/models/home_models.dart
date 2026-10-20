class FeatureModel {
  final String name;
  final String image;

  /// Route name (see `AppRouterKeys`) opened when the feature is tapped.
  final String routeName;

  /// Stretch the artwork to fill its tile instead of fitting it.
  final bool fill;

  const FeatureModel({
    required this.name,
    required this.image,
    required this.routeName,
    this.fill = false,
  });
}

class PrayTimeModel {
  final String time;
  final String img;
  final String prayTitle;

  const PrayTimeModel({
    required this.time,
    required this.img,
    required this.prayTitle,
  });
}
