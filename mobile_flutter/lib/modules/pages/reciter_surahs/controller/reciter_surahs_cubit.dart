import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/audio_models.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/utils/functions/safe_cubit.dart';

part 'reciter_surahs_state.dart';

class ReciterSurahsCubit extends SafeCubit<ReciterSurahsState> {
  ReciterSurahsCubit() : super(const ReciterSurahsState());

  static ReciterSurahsCubit get(BuildContext context) =>
      BlocProvider.of<ReciterSurahsCubit>(context);

  /// Builds the list of surahs available for a moshaf. [surahList] is the
  /// comma-separated list of surah numbers the reciter actually has
  /// (e.g. "1,2,3"); when null/empty all 114 surahs are listed.
  Future<void> readJson({String? surahList}) async {
    final String response = await rootBundle.loadString(
      'assets/json/surah.json',
    );
    final data = json.decode(response);
    final available = (surahList ?? '')
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toSet();
    final items = <SurahModel>[];
    for (final item in data["chapters"]) {
      final Surah surahItem = Surah.fromMap(item);
      if (available.isNotEmpty && !available.contains(surahItem.id)) continue;
      final num = surahItem.id.toString().padLeft(3, '0');
      items.add(SurahModel(name: surahItem.arabicName, url: "$num.mp3"));
    }
    emit(ReciterSurahsState(surahs: List.unmodifiable(items)));
  }
}
