import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../pages/azkar/view/azkar_screen.dart';
import '../../../pages/hadiths/view/hadiths_screen.dart';
import '../../../pages/home/view/home_screen.dart';
import '../../../pages/settings/view/settings_screen.dart';
import '../../../pages/tasbih/view/tasbih_screen.dart';

part 'navigation_bar_state.dart';

class NavigationBarCubit extends SafeCubit<NavigationBarState> {
  NavigationBarCubit() : super(const NavigationBarState());

  static NavigationBarCubit get(BuildContext context) =>
      BlocProvider.of<NavigationBarCubit>(context);

  static const List<Widget> pages = [
    HomeScreen(),
    HadithsScreen(),
    AzkarScreen(),
    TasbihScreen(),
    SettingsScreen(),
  ];

  int get selectedIndex => state.selectedIndex;

  void changePage(int index) {
    if (index == state.selectedIndex) return;
    emit(
      NavigationBarState(
        selectedIndex: index,
        visited: Set.unmodifiable({...state.visited, index}),
      ),
    );
  }
}
