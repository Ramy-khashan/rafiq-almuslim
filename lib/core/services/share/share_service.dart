import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../utils/constant/app_links.dart';
import '../../utils/constant/app_string.dart';
import 'share_content.dart';

/// Opens the system share sheet for the app link, a text, or a rendered
/// share card.
class ShareService {
  ShareService._();

  /// Output width of share images (1080 px, WhatsApp-status friendly).
  static const double imageWidth = 1080;

  static String get appMessage =>
      'أنصحك بتطبيق "${AppString.appTitle}" 🌿\n'
      'القرآن الكريم، الأحاديث، الأذكار، مواقيت الصلاة والقبلة في تطبيق واحد.\n'
      '${AppLinks.shareLink}';

  static Future<void> shareApp(BuildContext context) =>
      SharePlus.instance.share(
        ShareParams(
          text: appMessage,
          subject: AppString.appTitle,
          sharePositionOrigin: _origin(context),
        ),
      );

  static Future<void> shareText(BuildContext context, ShareContent content) =>
      SharePlus.instance.share(
        ShareParams(
          text: content.toPlainText(AppLinks.shareLink),
          sharePositionOrigin: _origin(context),
        ),
      );

  /// Captures the [RepaintBoundary] behind [boundaryKey] at [imageWidth]
  /// and shares it as a PNG.
  static Future<void> shareImage(
    BuildContext context,
    GlobalKey boundaryKey,
  ) async {
    final origin = _origin(context);
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: imageWidth / boundary.size.width,
    );
    final ByteData? data;
    try {
      data = await image.toByteData(format: ui.ImageByteFormat.png);
    } finally {
      image.dispose();
    }
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/rafiq_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(data!.buffer.asUint8List(), flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        // WhatsApp on Android keeps the text as the image caption; on iOS an
        // extra text item makes some apps drop the image, so send it alone.
        text: Platform.isAndroid
            ? 'عبر تطبيق ${AppString.appTitle}\n${AppLinks.shareLink}'
            : null,
        sharePositionOrigin: origin,
      ),
    );
  }

  /// Anchor for the iPad share popover.
  static Rect? _origin(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
