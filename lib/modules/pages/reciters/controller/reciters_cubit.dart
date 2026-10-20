import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/shikhs.dart';
import '../../../../core/models/audio_models.dart';
import '../../../../core/utils/functions/safe_cubit.dart';

part 'reciters_state.dart';

class RecitersCubit extends SafeCubit<RecitersState> {
  RecitersCubit() : super(const RecitersState());

  static RecitersCubit get(BuildContext context) =>
      BlocProvider.of<RecitersCubit>(context);

  List<QuranAudioModel> get reciters => SheikhData.sheikh;

  /// Opens [index]'s moshaf list, or closes it when already open.
  void toggle(int index) => emit(
    RecitersState(expandedIndex: state.expandedIndex == index ? -1 : index),
  );
}
