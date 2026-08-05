enum CalendarMode { agenda, day, week, month }

class CalendarState {
  final CalendarMode mode;
  final DateTime selectedDate;

  const CalendarState({
    this.mode = CalendarMode.month,
    required this.selectedDate,
  });

  CalendarState copyWith({
    CalendarMode? mode,
    DateTime? selectedDate,
  }) {
    return CalendarState(
      mode: mode ?? this.mode,
      selectedDate: selectedDate ?? this.selectedDate,
    );
  }
}
