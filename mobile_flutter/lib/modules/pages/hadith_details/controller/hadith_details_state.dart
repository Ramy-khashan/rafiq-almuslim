part of 'hadith_details_cubit.dart';

class HadithDetailsState extends Equatable {
  const HadithDetailsState({
    this.status = LoadStatus.loading,
    this.hadiths = const [],
    this.page = 1,
    this.totalPages = 1,
    this.pageIndex = 0,
    this.loadingMore = false,
    this.loadMoreFailed = false,
  });

  final LoadStatus status;
  final List<HadithsDetailsModel> hadiths;

  /// Last API page loaded (1-based) and how many exist.
  final int page;
  final int totalPages;

  /// Hadith shown in the pager.
  final int pageIndex;
  final bool loadingMore;

  /// The last load-more failed; retried when the user moves back and forth.
  final bool loadMoreFailed;

  bool get hasMore => page < totalPages;

  HadithDetailsState copyWith({
    LoadStatus? status,
    List<HadithsDetailsModel>? hadiths,
    int? page,
    int? totalPages,
    int? pageIndex,
    bool? loadingMore,
    bool? loadMoreFailed,
  }) => HadithDetailsState(
    status: status ?? this.status,
    hadiths: hadiths ?? this.hadiths,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    pageIndex: pageIndex ?? this.pageIndex,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );

  @override
  List<Object> get props => [
    status,
    hadiths,
    page,
    totalPages,
    pageIndex,
    loadingMore,
    loadMoreFailed,
  ];
}
