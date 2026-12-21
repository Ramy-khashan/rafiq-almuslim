part of '../azkar_details_cubit.dart';

/// Repetition counters, one per zikr, capped at the zikr's REPEAT count.
mixin AzkarCounterMixin on SafeCubit<AzkarDetailsState> {
  /// How many times the zikr at [index] should be said.
  int targetOf(int index) {
    final z = state.azkar[index];
    return zikrRepeat(z.rEPEAT, z.aRABICTEXT);
  }

  bool isComplete(int index) => state.counters[index] >= targetOf(index);

  void increase(int index) {
    if (index < 0 || index >= state.counters.length) return;
    if (isComplete(index)) return;
    final next = [...state.counters]..[index] += 1;
    emit(state.copyWith(counters: List.unmodifiable(next)));
  }
}
