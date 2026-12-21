part of 'mushaf_index_cubit.dart';

class MushafIndexState extends Equatable {
  const MushafIndexState({this.surahs = const []});

  final List<FullQuranModel> surahs;

  @override
  List<Object> get props => [surahs];
}
