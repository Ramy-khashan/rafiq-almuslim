import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/arrow_moving.dart';
import '../../../../../core/components/loading_item.dart';
import '../../../../../core/components/favorite_button.dart';
import '../../../../../core/components/share/share_sheet.dart';
import '../../../../../core/services/favorites/favorites.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/hadith_models.dart';
import '../../../../../core/services/share/share_content.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/hadith_details_cubit.dart';

class HadithPager extends StatefulWidget {
  const HadithPager({super.key});

  @override
  State<HadithPager> createState() => _HadithPagerState();
}

class _HadithPagerState extends State<HadithPager> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(bool next) {
    const d = Duration(milliseconds: 400);
    next
        ? _controller.nextPage(duration: d, curve: Curves.easeInOut)
        : _controller.previousPage(duration: d, curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = HadithDetailsCubit.get(context);
    return BlocBuilder<HadithDetailsCubit, HadithDetailsState>(
      buildWhen: (p, c) =>
          p.hadiths != c.hadiths ||
          p.pageIndex != c.pageIndex ||
          p.loadingMore != c.loadingMore,
      builder: (context, state) {
        final count = state.hadiths.length;
        return Row(
          children: [
            Expanded(
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _controller,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: cubit.onPageChanged,
                    itemCount: count,
                    itemBuilder: (context, index) =>
                        HadithPage(hadith: state.hadiths[index]),
                  ),
                  ArrowMovingItem(
                    visible: state.pageIndex + 1 < count,
                    isPrevious: false,
                    onTap: () => _go(true),
                  ),
                  ArrowMovingItem(
                    visible: state.pageIndex != 0,
                    isPrevious: true,
                    onTap: () => _go(false),
                  ),
                ],
              ),
            ),
            if (state.loadingMore) const LoadingItem(),
          ],
        );
      },
    );
  }
}

class HadithPage extends StatelessWidget {
  const HadithPage({super.key, required this.hadith});

  final HadithsDetailsModel hadith;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: context.contentPadding(top: 12.height, bottom: 80.height),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              ShareIconButton(
                onPressed: () => showShareSheet(
                  context,
                  ShareContent.hadith(
                    text: hadith.arab ?? '',
                    bookName: HadithDetailsCubit.get(context).bookName,
                    number: hadith.number,
                  ),
                ),
              ),
              FavoriteButton(
                color: context.palette.primary,
                favorite: () {
                  final cubit = HadithDetailsCubit.get(context);
                  return Favorite(
                    kind: FavoriteKind.hadith,
                    key: '${cubit.slug}:${hadith.number}',
                    title:
                        '${cubit.bookName} - حديث رقم ${convertToArabic('${hadith.number}')}',
                    text: hadith.arab ?? '',
                  );
                },
              ),
              const Spacer(),
              CircleAvatar(
                radius: 22.radius,
                backgroundColor: AppColors.primary.withValues(alpha: 0.7),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    convertToArabic(hadith.number.toString()),
                    style: TextStyle(
                      fontSize: 22.fontSize,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 7.height),
          SelectableText(
            hadith.arab.toString(),
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 21.fontSize,
              color: context.palette.text,
              fontFamily: AppFonts.kitab,
            ),
          ),
        ],
      ),
    );
  }
}
