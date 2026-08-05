enum FocusSessionMode { work, shortBreak, longBreak }

class FocusModeState {
  final FocusSessionMode mode;
  final int remainingSeconds;
  final bool isRunning;

  const FocusModeState({
    this.mode = FocusSessionMode.work,
    this.remainingSeconds = 1500, // 25 minutes
    this.isRunning = false,
  });

  FocusModeState copyWith({
    FocusSessionMode? mode,
    int? remainingSeconds,
    bool? isRunning,
  }) {
    return FocusModeState(
      mode: mode ?? this.mode,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}
