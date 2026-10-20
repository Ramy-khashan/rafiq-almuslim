part of '../hadith_details_cubit.dart';

/// Loads the first API page, then the next one whenever the reader reaches
/// the last loaded hadith. Requires [cache] and [slug].
mixin HadithPaginationMixin on SafeCubit<HadithDetailsState> {
  HadithCacheRepository get cache;
  String get slug;

  Future<void> loadFirstPage() async {
    emit(state.copyWith(status: LoadStatus.loading, loadMoreFailed: false));
    final response = await cache.getPage(slug, 1);
    response.fold(
      (_) => emit(state.copyWith(status: LoadStatus.failure)),
      (right) => emit(
        state.copyWith(
          status: LoadStatus.success,
          hadiths: List.unmodifiable(right.items),
          totalPages: right.totalPages,
          page: 1,
          pageIndex: 0,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    final s = state;
    if (s.loadingMore ||
        s.status != LoadStatus.success ||
        s.loadMoreFailed ||
        !s.hasMore) {
      return;
    }
    emit(s.copyWith(loadingMore: true));
    final response = await cache.getPage(slug, s.page + 1);
    response.fold(
      // Keep what is already loaded; just remember the failure.
      (_) => emit(state.copyWith(loadingMore: false, loadMoreFailed: true)),
      (right) => emit(
        state.copyWith(
          loadingMore: false,
          page: state.page + 1,
          totalPages: right.totalPages,
          hadiths: List.unmodifiable([...state.hadiths, ...right.items]),
        ),
      ),
    );
  }
}
