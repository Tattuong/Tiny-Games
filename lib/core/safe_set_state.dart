import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Schedules [setState] safely when called from Flame game loops / onLoad.
void safeSetState(State state, VoidCallback fn) {
  if (!state.mounted) return;
  void apply() {
    if (state.mounted) {
      // ignore: invalid_use_of_protected_member
      state.setState(fn);
    }
  }

  final phase = SchedulerBinding.instance.schedulerPhase;
  if (phase == SchedulerPhase.idle || phase == SchedulerPhase.postFrameCallbacks) {
    apply();
  } else {
    WidgetsBinding.instance.addPostFrameCallback((_) => apply());
  }
}
