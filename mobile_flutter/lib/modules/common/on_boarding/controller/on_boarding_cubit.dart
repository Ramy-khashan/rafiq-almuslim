import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/app_models.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/safe_cubit.dart';

part 'on_boarding_state.dart';

class OnBoardingCubit extends SafeCubit<OnBoardingState> {
  OnBoardingCubit() : super(const OnBoardingState());

  static OnBoardingCubit get(BuildContext context) =>
      BlocProvider.of<OnBoardingCubit>(context);

  static final List<OnBoardingModel> items = [
    const OnBoardingModel(
      image: "app_logo.png",
      title: "رفيق المسلم",
      description:
          "رفيقك اليومي في رحلتك الإيمانية\nالقرآن والأذكار والأحاديث والتسبيح في مكان واحد",
    ),
    OnBoardingModel(
      image: "quran.png",
      title: "القرآن الكريم",
      description:
          "اقرأ واستمع للقرآن بأصوات أكثر من ${convertToArabic(100.toString())} قارئ\nمع التفسير والترجمة",
    ),
    OnBoardingModel(
      image: "azkar.png",
      title: "الأذكار والأدعية",
      description:
          "أكثر من ${convertToArabic(130.toString())} باب من الأذكار والأدعية\nمع إشعارات تذكيرية يومية باللغتين العربية والإنجليزية",
    ),
    const OnBoardingModel(
      image: "prayer.png",
      title: "مواقيت الصلاة والتسبيح",
      description:
          "تنبيهات أوقات الصلاة حسب موقعك الجغرافي\nمع المسبحة الإلكترونية والقبلة",
    ),
  ];

  bool get isLast => state.selectedPage == items.length - 1;

  void onPageChanged(int index) => emit(OnBoardingState(selectedPage: index));
}
