import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../config/routing/app_router_keys.dart';
import '../../../../core/models/home_models.dart';
import '../../../../core/services/prayer/prayer_location.dart';
import '../../../../core/services/prayer/prayer_scheduler.dart';
import '../../../../core/services/prayer/prayer_times_repository.dart';
import '../../../../core/utils/constant/app_assets.dart';
import '../../../../core/utils/functions/safe_cubit.dart';

part 'home_state.dart';
part 'mixins/prayer_location_mixin.dart';
part 'mixins/next_prayer_mixin.dart';
part 'mixins/prayer_times_mixin.dart';

/// Home tab: prayer times for the saved location, the next-prayer countdown
/// and the feature shortcuts. Provided app-wide (see `QuranApp`) so times are
/// ready before the tab is opened.
///
/// The logic lives in focused mixins:
/// * [PrayerLocationMixin] - saved / GPS location;
/// * [NextPrayerMixin] - the upcoming prayer behind the countdown;
/// * [PrayerTimesMixin] - today's times, midnight and cache refreshes.
class HomeCubit extends SafeCubit<HomeState>
    with PrayerLocationMixin, NextPrayerMixin, PrayerTimesMixin {
  HomeCubit() : super(const HomeState()) {
    listenToPrayerCache();
  }

  static HomeCubit get(BuildContext context) =>
      BlocProvider.of<HomeCubit>(context);

  static const List<FeatureModel> features = [
    FeatureModel(
      name: "القرآن",
      subtitle: "المصحف بصفحات المدينة",
      icon: FontAwesomeIcons.bookQuran,
      routeName: AppRouterKeys.mushafIndex,
    ),
    FeatureModel(
      name: "تعلّم القرآن",
      subtitle: "الآيات مع التفسير والتلاوة",
      icon: FontAwesomeIcons.bookOpenReader,
      routeName: AppRouterKeys.quranIndex,
    ),
    FeatureModel(
      name: "التفسير",
      subtitle: "ثمانية تفاسير من علماء مصر والأزهر",
      icon: FontAwesomeIcons.bookOpen,
      routeName: AppRouterKeys.tafsir,
    ),
    FeatureModel(
      name: "سماع القرآن",
      subtitle: "تلاوات القرّاء كاملة",
      icon: FontAwesomeIcons.solidHeadphones,
      routeName: AppRouterKeys.reciters,
    ),
    FeatureModel(
      name: "القبلة",
      subtitle: "اتجاه الكعبة من مكانك",
      icon: FontAwesomeIcons.kaaba,
      routeName: AppRouterKeys.qiblah,
    ),
    FeatureModel(
      name: "المفضلة",
      subtitle: "آيات وأحاديث وأذكار حفظتها",
      icon: FontAwesomeIcons.solidHeart,
      routeName: AppRouterKeys.favorites,
    ),
  ];

  @override
  void showMessage(String text) =>
      emit(state.copyWith(message: HomeMessage(text)));

  @override
  Future<void> close() {
    disposePrayerTimes();
    nextPrayer.dispose();
    return super.close();
  }
}
