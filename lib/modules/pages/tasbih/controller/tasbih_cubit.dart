import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constant/storage_key.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import '../../../../core/utils/functions/shared_preferance_utils.dart';

part 'tasbih_state.dart';

class TasbihCubit extends SafeCubit<TasbihState> {
  TasbihCubit() : super(TasbihInitial());
  static TasbihCubit get(BuildContext context) =>
      BlocProvider.of<TasbihCubit>(context);
  int tasbih = 0;

  static String milestoneText(int count) {
    if (count <= 0) return 'اضغط للتسبيح';
    final c = count % 100;
    switch (c) {
      case 0:
        return 'أتممت ${convertToArabic(count.toString())} تسبيحة';
      case 33:
        return 'سبحان الله ${convertToArabic('33')} مرة';
      case 66:
        return 'الحمد لله ${convertToArabic('33')} مرة';
      case 99:
        return 'الله أكبر ${convertToArabic('33')} مرة';
    }
    if (c < 33) return 'سبحان الله';
    if (c < 66) return 'الحمد لله';
    return 'الله أكبر';
  }

  void getPrayer() {
    final prayerVal = PreferenceUtils.getString(StorageKey.tasbihCount);
    tasbih = int.tryParse(prayerVal) ?? 0;
    emit(GetTasbihValuesState());
  }

  bool isPressed = false;

  void onTapUp() {
    emit(TasbihInitial());
    isPressed = false;
    tasbih++;
    PreferenceUtils.setString(StorageKey.tasbihCount, tasbih.toString());
    emit(OnPressUpState());
  }

  void onTapCancel() {
    emit(TasbihInitial());
    isPressed = false;
    emit(OnPressUpState());
  }

  void onTapDown() {
    emit(TasbihInitial());
    isPressed = true;
    emit(OnPressDownState());
  }

  void reset() {
    tasbih = 0;
    PreferenceUtils.setString(StorageKey.tasbihCount, tasbih.toString());
    emit(ResetTasbihState());
  }
}
