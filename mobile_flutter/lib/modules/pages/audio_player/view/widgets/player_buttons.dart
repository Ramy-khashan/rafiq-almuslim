import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/models/audio_models.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Small translucent circular button for the header.
class PlayerCircleButton extends StatelessWidget {
  final IconData? icon;
  final FaIconData? faIcon;
  final String tooltip;
  final VoidCallback onTap;
  const PlayerCircleButton({
    super.key,
    this.icon,
    this.faIcon,
    required this.tooltip,
    required this.onTap,
  }) : assert(icon != null || faIcon != null);

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42.radius,
          height: 42.radius,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
          ),
          child: Center(
            child: faIcon != null
                ? FaIcon(faIcon, color: Colors.white, size: 16.radius)
                : Icon(icon, color: Colors.white, size: 18.radius),
          ),
        ),
      ),
    );
  }
}

/// Large play / pause / loading button.
class MainPlayButton extends StatelessWidget {
  final ButtonState state;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  const MainPlayButton({
    super.key,
    required this.state,
    required this.onPlay,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    final size = 70.radius;
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x44045C5D),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: switch (state) {
        ButtonState.loading => Center(
          child: SizedBox(
            width: 28.radius,
            height: 28.radius,
            child: const CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
        ButtonState.paused => IconButton(
          tooltip: 'تشغيل',
          onPressed: onPlay,
          icon: const Icon(PhosphorIconsFill.play),
          iconSize: 36.radius,
          color: Colors.white,
        ),
        ButtonState.playing => IconButton(
          tooltip: 'إيقاف مؤقت',
          onPressed: onPause,
          icon: const Icon(PhosphorIconsFill.pause),
          iconSize: 36.radius,
          color: Colors.white,
        ),
      },
    );
  }
}
