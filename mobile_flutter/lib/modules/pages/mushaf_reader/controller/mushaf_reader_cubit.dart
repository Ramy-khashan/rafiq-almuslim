import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/reading/reading_positions.dart';
import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';

part 'mushaf_reader_state.dart';
part 'mixins/mushaf_page_bookmark_mixin.dart';

/// Mushaf page reader for one surah's page range. Page tracking, last-read
/// position and bookmarks live in [MushafPageBookmarkMixin].
class MushafReaderCubit extends SafeCubit<MushafReaderState>
    with MushafPageBookmarkMixin {
  /// [surahIndex] is the index in the surah list, [firstPage] / [lastPage]
  /// the mushaf page range of that surah and [initialPage] the absolute page
  /// to open (defaults to [firstPage]).
  MushafReaderCubit({
    required this.surahIndex,
    required this.firstPage,
    required this.lastPage,
    int? initialPage,
    this.spansSurahs = false,
  }) : super(
         MushafReaderState(
           selectedPage: (initialPage ?? firstPage).clamp(firstPage, lastPage),
         ),
       ) {
    loadBookmarks();
    saveLastRead(state.selectedPage);
  }

  @override
  final int surahIndex;
  @override
  final int firstPage;
  final int lastPage;

  /// The pages are a range across surahs (wird / juz), not one surah's.
  @override
  final bool spansSurahs;

  int get pageCount => lastPage - firstPage + 1;

  /// PageView index of the page shown first.
  int get initialOffset => state.selectedPage - firstPage;

  static MushafReaderCubit get(BuildContext context) =>
      BlocProvider.of<MushafReaderCubit>(context);
}
