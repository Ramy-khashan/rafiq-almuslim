part of 'on_boarding_cubit.dart';

class OnBoardingState extends Equatable {
  const OnBoardingState({this.selectedPage = 0});

  final int selectedPage;

  @override
  List<Object> get props => [selectedPage];
}
