part of '../mushaf_reader_cubit.dart';

/// Current page, last-read position and bookmarks (all persisted).
/// Requires [surahIndex] and [firstPage].
mixin MushafPageBookmarkMixin on SafeCubit<MushafReaderState> {
  int get surahIndex;
  int get firstPage;
  bool get spansSurahs;

  /// [pageOffset] is the PageView index inside this surah.
  void onPageChanged(int pageOffset) {
    final page = firstPage + pageOffset;
    saveLastRead(page);
    emit(state.copyWith(selectedPage: page));
  }

  void saveLastRead(int page) {
    // Across surahs the page decides the surah when reopening (-1).
    PreferenceUtils.setInt(
      StorageKey.lastReadSurahIndex,
      spansSurahs ? -1 : surahIndex,
    );
    PreferenceUtils.setInt(
      StorageKey.lastReadPage,
      page,
    ).then((_) => ReadingPositions.revision.value++);
  }

  void loadBookmarks() {
    final list = PreferenceUtils.getStringList(
      StorageKey.mushafBookmarks,
    ).map(int.tryParse).whereType<int>().toList()..sort();
    emit(state.copyWith(bookmarks: List.unmodifiable(list)));
  }

  /// Adds or removes [page] (the current page by default).
  void toggleBookmark([int? page]) {
    final p = page ?? state.selectedPage;
    final marks = state.bookmarks.contains(p)
        ? ([...state.bookmarks]..remove(p))
        : ([...state.bookmarks, p]..sort());
    emit(state.copyWith(bookmarks: List.unmodifiable(marks)));
    PreferenceUtils.setStringList(
      StorageKey.mushafBookmarks,
      marks.map((e) => '$e').toList(),
    );
  }
}
