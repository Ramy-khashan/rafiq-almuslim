import 'package:flutter_bloc/flutter_bloc.dart';

/// A [Cubit] whose [emit] silently ignores calls after [close].
///
/// Async work (network, disk, audio streams) routinely finishes after the
/// screen that owns the cubit has been popped; a plain Cubit throws a
/// `StateError` in that case, which would surface as an unhandled error.
abstract class SafeCubit<S> extends Cubit<S> {
  SafeCubit(super.initialState);

  @override
  void emit(S state) {
    if (isClosed) return;
    super.emit(state);
  }
}
