part of 'reciter_surahs_cubit.dart';

class ReciterSurahsState extends Equatable {
  const ReciterSurahsState({this.surahs = const []});

  final List<SurahModel> surahs;

  @override
  List<Object> get props => [surahs];
}
