import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class FeatureModel {
  final String name;

  /// One line saying what the feature does.
  final String subtitle;

  /// Glyph drawn in gold inside the card's arch.
  final FaIconData icon;

  /// Route name (see `AppRouterKeys`) opened when the feature is tapped.
  final String routeName;

  const FeatureModel({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.routeName,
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
