part of 'mushaf_reader_cubit.dart';

class MushafReaderState extends Equatable {
  const MushafReaderState({
    required this.selectedPage,
    this.bookmarks = const [],
  });

  /// Absolute mushaf page (1-604) currently shown.
  final int selectedPage;

  /// Bookmarked pages, sorted.
  final List<int> bookmarks;

  bool get isCurrentBookmarked => bookmarks.contains(selectedPage);

  MushafReaderState copyWith({int? selectedPage, List<int>? bookmarks}) =>
      MushafReaderState(
        selectedPage: selectedPage ?? this.selectedPage,
        bookmarks: bookmarks ?? this.bookmarks,
      );

  @override
  List<Object> get props => [selectedPage, bookmarks];
}
