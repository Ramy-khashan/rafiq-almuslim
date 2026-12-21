import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Breakpoints {
  /// Shortest side at which a screen counts as a tablet. Using the shortest
  /// side (not the width) keeps a phone a phone when it is rotated.
  static const double tablet = 600;

  /// Only used to pick a larger ScreenUtil design frame; desktops are laid
  /// out as tablets.
  static const double desktop = 1024;
}

/// Figma/design frame the app is laid out against (portrait phone).
const Size kMobileDesignSize = Size(390, 844);

/// Design frames used for larger screens. They are a little smaller than real
/// tablets so sizes grow ~10% instead of being blown up by the phone frame.
const Size kTabletDesignSize = Size(700, 960);
const Size kDesktopDesignSize = Size(1440, 900);

/// Widest a reading column / list gets on tablets and desktops (logical px).
const double kMaxContentWidth = 720;

enum DeviceType {
  mobilePortrait,
  mobileLandscape,
  tabletPortrait,
  tabletLandscape;

  bool get isMobile => this == mobilePortrait || this == mobileLandscape;
  bool get isTablet => !isMobile;
  bool get isPortrait => this == mobilePortrait || this == tabletPortrait;
  bool get isLandscape => !isPortrait;

  static DeviceType fromSize(Size size) {
    final tablet = size.shortestSide >= Breakpoints.tablet;
    final landscape = size.width > size.height;
    if (tablet) return landscape ? tabletLandscape : tabletPortrait;
    return landscape ? mobileLandscape : mobilePortrait;
  }

  /// Picks the value for this device. Missing values fall back to the
  /// closest one given: landscape → portrait, tablet → mobile.
  T select<T>({
    required T mobilePortrait,
    T? mobileLandscape,
    T? tabletPortrait,
    T? tabletLandscape,
  }) => switch (this) {
    DeviceType.mobilePortrait => mobilePortrait,
    DeviceType.mobileLandscape => mobileLandscape ?? mobilePortrait,
    DeviceType.tabletPortrait => tabletPortrait ?? mobilePortrait,
    DeviceType.tabletLandscape =>
      tabletLandscape ?? tabletPortrait ?? mobileLandscape ?? mobilePortrait,
  };
}

class ResponsiveInfo {
  final Size size;
  final TextScaler textScaler;

  const ResponsiveInfo({required this.size, required this.textScaler});

  double get width => size.width;
  double get height => size.height;
  double get shortestSide => size.shortestSide;

  DeviceType get deviceType => DeviceType.fromSize(size);

  bool get isMobilePortrait => deviceType == DeviceType.mobilePortrait;
  bool get isMobileLandscape => deviceType == DeviceType.mobileLandscape;
  bool get isTabletPortrait => deviceType == DeviceType.tabletPortrait;
  bool get isTabletLandscape => deviceType == DeviceType.tabletLandscape;
  bool get isMobile => deviceType.isMobile;
  bool get isTablet => deviceType.isTablet;
  bool get isPortrait => deviceType.isPortrait;
  bool get isLandscape => deviceType.isLandscape;

  double scaleText(double fontSize) => textScaler.scale(fontSize);

  /// How much the user's accessibility text size enlarges text (>= 1).
  double get textFactor => math.max(1, textScaler.scale(14) / 14);
}

class ResponsiveUtils {
  const ResponsiveUtils._();

  /// Reads only size and text scale so dependants rebuild for those changes
  /// and not for every MediaQuery change (insets, padding...).
  static ResponsiveInfo of(BuildContext context) {
    return ResponsiveInfo(
      size: MediaQuery.sizeOf(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
  }

  static DeviceType deviceTypeOf(BuildContext context) =>
      DeviceType.fromSize(MediaQuery.sizeOf(context));

  /// See [DeviceType.select] for how missing values fall back.
  static T byDevice<T>({
    required BuildContext context,
    required T mobilePortrait,
    T? mobileLandscape,
    T? tabletPortrait,
    T? tabletLandscape,
  }) => deviceTypeOf(context).select(
    mobilePortrait: mobilePortrait,
    mobileLandscape: mobileLandscape,
    tabletPortrait: tabletPortrait,
    tabletLandscape: tabletLandscape,
  );

  static T byOrientation<T>({
    required BuildContext context,
    required T portrait,
    required T landscape,
  }) => deviceTypeOf(context).isPortrait ? portrait : landscape;

  static double font(BuildContext context, double size) {
    final multiplier = byDevice(
      context: context,
      mobilePortrait: 1.0,
      mobileLandscape: 1.1,
      tabletPortrait: 1.25,
      tabletLandscape: 1.3,
    );
    return of(context).scaleText(size * multiplier);
  }

  static EdgeInsets padding(BuildContext context) {
    return byDevice(
      context: context,
      mobilePortrait: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      mobileLandscape: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      tabletPortrait: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      tabletLandscape: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
    );
  }

  static int gridColumns(BuildContext context) {
    return byDevice(
      context: context,
      mobilePortrait: 2,
      mobileLandscape: 3,
      tabletPortrait: 3,
      tabletLandscape: 4,
    );
  }

  /// Aspect ratio for grid cells about [baseHeight] tall at [gridColumns].
  static double gridAspectRatio(
    BuildContext context, {
    double baseHeight = 110,
  }) {
    final itemHeight =
        baseHeight *
        byDevice(
          context: context,
          mobilePortrait: 1.0,
          mobileLandscape: 1.7,
          tabletPortrait: 1.2,
        );
    final itemWidth = MediaQuery.sizeOf(context).width / gridColumns(context);
    return itemWidth / itemHeight;
  }

  /// Horizontal gutter that keeps content at most [maxWidth] wide, centred.
  static double gutter(
    BuildContext context, {
    double maxWidth = kMaxContentWidth,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    return math.max(padding(context).left, (width - maxWidth) / 2);
  }
}

extension ResponsiveContext on BuildContext {
  ResponsiveInfo get responsive => ResponsiveUtils.of(this);
  DeviceType get deviceType => ResponsiveUtils.deviceTypeOf(this);

  bool get isMobilePortrait => deviceType == DeviceType.mobilePortrait;
  bool get isMobileLandscape => deviceType == DeviceType.mobileLandscape;
  bool get isTabletPortrait => deviceType == DeviceType.tabletPortrait;
  bool get isTabletLandscape => deviceType == DeviceType.tabletLandscape;
  bool get isMobile => deviceType.isMobile;
  bool get isTablet => deviceType.isTablet;
  bool get isPortrait => deviceType.isPortrait;
  bool get isLandscape => deviceType.isLandscape;

  /// Tablet (portrait or landscape).
  bool get isLargeScreen => isTablet;

  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  EdgeInsets get safeAreaPadding => MediaQuery.paddingOf(this);

  double font(double size) => ResponsiveUtils.font(this, size);
  EdgeInsets get adaptivePadding => ResponsiveUtils.padding(this);
  int get gridColumns => ResponsiveUtils.gridColumns(this);

  /// Accessibility text enlargement (>= 1); multiply fixed row heights by it.
  double get textFactor => responsive.textFactor;

  /// Side gutter that centres content in a [kMaxContentWidth] column.
  double contentGutter({double maxWidth = kMaxContentWidth}) =>
      ResponsiveUtils.gutter(this, maxWidth: maxWidth);

  /// Page padding: adaptive gutters, centred at most [maxWidth] wide.
  EdgeInsetsDirectional contentPadding({
    double top = 0,
    double bottom = 0,
    double maxWidth = kMaxContentWidth,
  }) {
    final side = contentGutter(maxWidth: maxWidth);
    return EdgeInsetsDirectional.fromSTEB(side, top, side, bottom);
  }

  /// Decode size in physical pixels for an image shown [logical] px wide.
  int cacheExtent(double logical) =>
      (logical * MediaQuery.devicePixelRatioOf(this)).round().clamp(1, 4096);

  /// See [DeviceType.select] for how missing values fall back.
  T byDevice<T>({
    required T mobilePortrait,
    T? mobileLandscape,
    T? tabletPortrait,
    T? tabletLandscape,
  }) => ResponsiveUtils.byDevice(
    context: this,
    mobilePortrait: mobilePortrait,
    mobileLandscape: mobileLandscape,
    tabletPortrait: tabletPortrait,
    tabletLandscape: tabletLandscape,
  );

  T byOrientation<T>({required T portrait, required T landscape}) =>
      ResponsiveUtils.byOrientation(
        context: this,
        portrait: portrait,
        landscape: landscape,
      );
}

/// Centres [child] and caps its width at [maxWidth] on large screens.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = kMaxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Picks the ScreenUtil design frame for the current device and orientation
/// so `.width` / `.height` / `.fontSize` stay close to 1:1 everywhere.
Size designSizeFor(Size screen) {
  final Size portraitBase = screen.shortestSide >= Breakpoints.desktop
      ? kDesktopDesignSize.flipped
      : DeviceType.fromSize(screen).isTablet
      ? kTabletDesignSize
      : kMobileDesignSize;
  return DeviceType.fromSize(screen).isLandscape
      ? portraitBase.flipped
      : portraitBase;
}

Widget screenUtilHandler({required Widget child}) {
  return Builder(
    builder: (context) {
      final size = MediaQuery.sizeOf(context);
      final landscape = DeviceType.fromSize(size).isLandscape;
      return ScreenUtilInit(
        designSize: designSizeFor(size),
        minTextAdapt: true,
        // Split-screen clamps the height scale; only useful in portrait
        // (in landscape it would inflate vertical spacing).
        splitScreenMode: !landscape,
        builder: (_, _) => child,
      );
    },
  );
}

Future<void> initScreenUtils() => ScreenUtil.ensureScreenSize();

extension SizeExtension on num {
  double get width => ScreenUtil().setWidth(this);
  double get height => ScreenUtil().setHeight(this);
  double get fontSize => ScreenUtil().setSp(this);
  double get radius => ScreenUtil().radius(this);
  EdgeInsets get edgeInsets => EdgeInsets.all(radius);
  SizedBox get toSizedBox => SizedBox.square(dimension: toDouble());
}
