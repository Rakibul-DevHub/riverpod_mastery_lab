import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class FocusTimerConfig {
  const FocusTimerConfig({
    this.durationSeconds = 15,
    this.pausedRemainingSeconds = 15,
    this.isRunning = false,
    this.linkedTaskId = 102,
    this.resetRevision = 0,
  });

  final int durationSeconds;
  final int pausedRemainingSeconds;
  final bool isRunning;
  final int? linkedTaskId;
  final int resetRevision;

  FocusTimerConfig copyWith({
    int? durationSeconds,
    int? pausedRemainingSeconds,
    bool? isRunning,
    int? Function()? linkedTaskId,
    int? resetRevision,
  }) {
    return FocusTimerConfig(
      durationSeconds: durationSeconds ?? this.durationSeconds,
      pausedRemainingSeconds:
          pausedRemainingSeconds ?? this.pausedRemainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      linkedTaskId: linkedTaskId != null ? linkedTaskId() : this.linkedTaskId,
      resetRevision: resetRevision ?? this.resetRevision,
    );
  }
}

/// Controls whether the Focus Timer card body is visible.
/// When false, the widget stops watching [focusTimerRemainingProvider],
/// triggering autoDispose and ref.onDispose().
class TimerVisibleNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final timerVisibleProvider = NotifierProvider<TimerVisibleNotifier, bool>(
  TimerVisibleNotifier.new,
);

/// Configuration and controls for the Focus Timer.
class TimerConfigNotifier extends Notifier<FocusTimerConfig> {
  @override
  FocusTimerConfig build() => const FocusTimerConfig();

  void selectLinkedTask(int? taskId) {
    state = state.copyWith(linkedTaskId: () => taskId);
  }

  void setPreset(int seconds) {
    state = state.copyWith(
      durationSeconds: seconds,
      pausedRemainingSeconds: seconds,
      isRunning: false,
      resetRevision: state.resetRevision + 1,
    );
  }

  void toggleRunning({required int currentRemainingSeconds}) {
    if (state.isRunning) {
      state = state.copyWith(
        isRunning: false,
        pausedRemainingSeconds: currentRemainingSeconds,
      );
    } else {
      final startFrom = currentRemainingSeconds <= 0
          ? state.durationSeconds
          : currentRemainingSeconds;
      state = state.copyWith(
        isRunning: true,
        pausedRemainingSeconds: startFrom,
      );
    }
  }

  void stopAtZero() {
    state = state.copyWith(
      isRunning: false,
      pausedRemainingSeconds: 0,
    );
  }

  void reset() {
    state = state.copyWith(
      isRunning: false,
      pausedRemainingSeconds: state.durationSeconds,
      resetRevision: state.resetRevision + 1,
    );
  }
}

final timerConfigProvider =
    NotifierProvider<TimerConfigNotifier, FocusTimerConfig>(
      TimerConfigNotifier.new,
    );

/// Section 3: StreamProvider.autoDispose emitting remaining seconds.
///
/// Automatically disposes its periodic timer via [ref.onDispose] when hidden
/// or when configuration changes.
final focusTimerRemainingProvider = StreamProvider.autoDispose<int>((ref) {
  final config = ref.watch(timerConfigProvider);

  if (!config.isRunning) {
    return Stream<int>.value(config.pausedRemainingSeconds);
  }

  final controller = StreamController<int>();
  var remaining = config.pausedRemainingSeconds;
  controller.add(remaining);

  final periodicTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
    if (remaining > 1) {
      remaining -= 1;
      controller.add(remaining);
    } else {
      remaining = 0;
      controller.add(0);
      timer.cancel();
      controller.close();
    }
  });

  ref.onDispose(() {
    periodicTimer.cancel();
    if (!controller.isClosed) {
      controller.close();
    }
  });

  return controller.stream;
});
