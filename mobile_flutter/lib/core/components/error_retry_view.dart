import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/color_model.dart';
import '../utils/functions/responsive.dart';

/// Centred icon + message + retry button for failed loads.
class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = PhosphorIconsRegular.wifiSlash,
    this.buttonLabel = 'إعادة المحاولة',
    this.iconColor,
    this.iconSize = 48,
  });

  final String message;
  final VoidCallback? onRetry;
  final IconData icon;
  final String buttonLabel;
  final Color? iconColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final sub = context.palette.textSub;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.width),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSize.radius, color: iconColor ?? sub),
            SizedBox(height: 16.height),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.fontSize, color: sub),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 20.height),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(PhosphorIconsRegular.arrowClockwise),
                label: Text(buttonLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
