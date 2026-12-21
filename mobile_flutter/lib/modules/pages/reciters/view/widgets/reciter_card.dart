import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/components/app_card.dart';
import '../../../../../core/models/audio_models.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Reciter header with an expandable list of recitations.
class ReciterCard extends StatelessWidget {
  final int index;
  final String name;
  final bool isExpanded;
  final List<Moshaf> moshafList;
  final VoidCallback onHeaderTap;
  final void Function(int) onMoshafTap;

  const ReciterCard({
    super.key,
    required this.index,
    required this.name,
    required this.isExpanded,
    required this.moshafList,
    required this.onHeaderTap,
    required this.onMoshafTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = 18.radius;
    final badge = 44.radius;
    return Container(
          margin: EdgeInsets.only(bottom: 12.height),
          decoration: appCardDecoration(context, radius: 18),
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(r),
                onTap: onHeaderTap,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.width,
                    vertical: 14.height,
                  ),
                  child: Row(
                    children: [
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 280),
                        child: Icon(
                          PhosphorIconsRegular.caretDown,
                          color: isExpanded ? AppColors.primary : Colors.grey,
                          size: 26.radius,
                        ),
                      ),
                      SizedBox(width: 12.width),
                      Container(
                        width: badge,
                        height: badge,
                        decoration: BoxDecoration(
                          color: context.palette.primaryBg,
                          borderRadius: BorderRadius.circular(12.radius),
                        ),
                        child: Icon(
                          PhosphorIconsRegular.userSound,
                          color: AppColors.primary,
                          size: 22.radius,
                        ),
                      ),
                      SizedBox(width: 12.width),
                      Expanded(
                        child: Text(
                          name,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.reciterName(
                            context,
                            color: context.palette.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity),
                secondChild: _MoshafList(
                  moshafList: moshafList,
                  onTap: onMoshafTap,
                ),
                crossFadeState: isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 320),
              ),
            ],
          ),
        )
        .animate(delay: (index * 70).clamp(0, 490).ms)
        .fade(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms);
  }
}

class _MoshafList extends StatelessWidget {
  const _MoshafList({required this.moshafList, required this.onTap});

  final List<Moshaf> moshafList;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18.radius)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < moshafList.length; i++)
            InkWell(
              onTap: () => onTap(i),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.width,
                  vertical: 12.height,
                ),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIconsRegular.playCircle,
                      color: Colors.white70,
                      size: 20.radius,
                    ),
                    SizedBox(width: 12.width),
                    Expanded(
                      child: Text(
                        moshafList[i].name ?? '',
                        textAlign: TextAlign.end,
                        style: AppTextStyles.moshafItem(
                          context,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
