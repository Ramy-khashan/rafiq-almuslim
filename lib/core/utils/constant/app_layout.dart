import 'package:flutter/widgets.dart';

import '../functions/responsive.dart';

class AppLayout {
  AppLayout._();

  static double navBarBottomPadding(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + 16.height;
}
