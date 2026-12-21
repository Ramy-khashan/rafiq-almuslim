import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/hadith_models.dart';
import '../../../../core/repository/hadith_cache/hadith_cache_repository.dart';
import '../../../../core/utils/constant/app_enum.dart';
import '../../../../core/utils/functions/safe_cubit.dart';

part 'hadith_details_state.dart';
part 'mixins/hadith_pagination_mixin.dart';

/// Hadiths of one book, one per page, loaded 50 at a time
/// (see [HadithPaginationMixin]).
class HadithDetailsCubit extends SafeCubit<HadithDetailsState>
    with HadithPaginationMixin {
  HadithDetailsCubit(this.cache, {required this.slug, required this.bookName})
    : super(const HadithDetailsState());

  /// Book title, shown on share images.
  final String bookName;

  /// Cache-first source: pages come from Hive when downloaded/read before,
  /// otherwise from the network (and are cached).
  @override
  final HadithCacheRepository cache;
  @override
  final String slug;

  static HadithDetailsCubit get(BuildContext context) =>
      BlocProvider.of<HadithDetailsCubit>(context);

  void onPageChanged(int index) {
    // Moving back lets a failed load-more try again at the end.
    final retry = index < state.hadiths.length - 1;
    emit(
      state.copyWith(
        pageIndex: index,
        loadMoreFailed: retry ? false : state.loadMoreFailed,
      ),
    );
    if (index >= state.hadiths.length - 1) loadMore();
  }
}
