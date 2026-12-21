import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/components/app_card.dart';
import '../../../../../core/components/surah_download_button.dart';
import '../../../../../core/models/audio_models.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_text_styles.dart';
import '../../../../../core/utils/functions/responsive.dart';

/// Ids needed to download a surah of this recitation.
typedef SurahDownloadIds = ({int reciterId, int moshafId, String server});

/// One surah row: name, download control and play badge.
class ReciterSurahTile extends StatelessWidget {
  const ReciterSurahTile({
    super.key,
    required this.index,
    required this.surah,
    required this.onTap,
    this.download,
    this.animated = true,
  });

  final int index;
  final SurahModel surah;
  final VoidCallback onTap;
  final SurahDownloadIds? download;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final ids = download;
    final badge = 42.radius;
    final tile = AppCard(
      margin: EdgeInsets.only(bottom: 8.height),
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: 14.width, vertical: 12.height),
      child: Row(
        children: [
          Expanded(
            child: Text(
              surah.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.quranTitle(
                context,
                color: context.palette.text,
              ),
            ),
          ),
          if (ids != null)
            SurahDownloadButton(
              reciterId: ids.reciterId,
              moshafId: ids.moshafId,
              server: ids.server,
              fileName: surah.url,
            ),
          Container(
            width: badge,
            height: badge,
            decoration: BoxDecoration(
              color: context.palette.primaryBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              PhosphorIconsFill.play,
              color: AppColors.primary,
              size: 24.radius,
            ),
          ),
          SizedBox(width: 4.width),
        ],
      ),
    );
    if (!animated) return tile;
    return tile
        .animate(delay: (index * 40).clamp(0, 400).ms)
        .fade(duration: 350.ms)
        .slideX(begin: 0.1, end: 0, duration: 350.ms);
  }
}
