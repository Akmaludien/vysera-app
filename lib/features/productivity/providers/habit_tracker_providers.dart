class HabitItem {
  final String id;
  final String title;
  final int streakDays;
  final bool isCompletedToday;

  HabitItem({
    required this.id,
    required this.title,
    this.streakDays = 0,
    this.isCompletedToday = false,
  });

  HabitItem copyWith({
    String? id,
    String? title,
    int? streakDays,
    bool? isCompletedToday,
  }) {
    return HabitItem(
      id: id ?? this.id,
      title: title ?? this.title,
      streakDays: streakDays ?? this.streakDays,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
    );
  }
}
