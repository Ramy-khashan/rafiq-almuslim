import 'package:flutter/widgets.dart';

import '../functions/responsive.dart';

/// Layout constants shared across screens.
class AppLayout {
  AppLayout._();

  /// Bottom padding for scrollables under the floating navigation bar
  /// (`Scaffold.extendBody: true`), so the last item is never hidden.
  ///
  /// With `extendBody` the Scaffold reports the nav bar height (and the
  /// system inset under it) as `MediaQuery.padding.bottom` to its body, so
  /// this follows the real bar size on every device and orientation.
  static double navBarBottomPadding(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + 16.height;
}
