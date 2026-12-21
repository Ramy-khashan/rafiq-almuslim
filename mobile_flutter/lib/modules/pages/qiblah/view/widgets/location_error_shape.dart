import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Card explaining why the compass cannot run, with one action to fix it.
class LocationErrorWidget extends StatelessWidget {
  const LocationErrorWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.buttonIcon = PhosphorIconsRegular.arrowClockwise,
    this.callback,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final IconData buttonIcon;
  final VoidCallback? callback;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.width),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: EdgeInsets.fromLTRB(
            24.width,
            32.height,
            24.width,
            24.height,
          ),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(28.radius),
            boxShadow: [
              BoxShadow(
                color: palette.primary.withValues(alpha: 0.1),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96.radius,
                height: 96.radius,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.primaryBg,
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.6),
                    width: 2,
                  ),
                ),
                child: Icon(icon, size: 48.radius, color: palette.primary),
              ),
              SizedBox(height: 20.height),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 20.fontSize,
                  fontWeight: FontWeight.w800,
                  color: palette.text,
                ),
              ),
              SizedBox(height: 8.height),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 14.fontSize,
                  height: 1.5,
                  color: palette.textSub,
                ),
              ),
              if (buttonLabel != null) ...[
                SizedBox(height: 24.height),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.height),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.radius),
                      ),
                    ),
                    icon: Icon(buttonIcon),
                    label: Text(
                      buttonLabel!,
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontSize: 16.fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: callback,
                  ),
                ),
              ],
            ],
          ),
        ),
      ).animate().fade(duration: 400.ms).slideY(begin: 0.06, end: 0),
    );
  }
}
