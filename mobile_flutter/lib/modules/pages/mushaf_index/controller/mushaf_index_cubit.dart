import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/quran_models.dart';
import '../../../../core/utils/functions/safe_cubit.dart';

part 'mushaf_index_state.dart';

/// Surah list (with page ranges) of the mushaf reader.
class MushafIndexCubit extends SafeCubit<MushafIndexState> {
  MushafIndexCubit() : super(const MushafIndexState());

  static MushafIndexCubit get(BuildContext context) =>
      BlocProvider.of<MushafIndexCubit>(context);

  Future<void> load() async {
    emit(MushafIndexState(surahs: await FullQuranModelLoader.loadAll()));
  }
}
