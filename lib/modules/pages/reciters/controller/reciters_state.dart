part of 'reciters_cubit.dart';

class RecitersState extends Equatable {
  const RecitersState({this.expandedIndex = -1});

  /// Reciter whose moshaf list is open, -1 when none.
  final int expandedIndex;

  @override
  List<Object> get props => [expandedIndex];
}
