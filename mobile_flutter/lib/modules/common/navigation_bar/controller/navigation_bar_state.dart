part of 'navigation_bar_cubit.dart';

class NavigationBarState extends Equatable {
  const NavigationBarState({this.selectedIndex = 0, this.visited = const {0}});

  final int selectedIndex;

  /// Tabs opened at least once. The others are not built (lazy tabs); once
  /// visited a tab stays alive inside the IndexedStack to keep its state.
  final Set<int> visited;

  @override
  List<Object> get props => [selectedIndex, visited];
}
