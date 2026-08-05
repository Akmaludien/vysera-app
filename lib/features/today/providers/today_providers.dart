class TodaySummary {
  final int completedTasksCount;
  final int pendingTasksCount;
  final int totalNotesCount;
  final String greeting;

  const TodaySummary({
    required this.completedTasksCount,
    required this.pendingTasksCount,
    required this.totalNotesCount,
    required this.greeting,
  });
}

class TodaySummaryNotifier {
  TodaySummary getSummary() {
    final hour = DateTime.now().hour;
    String greeting = 'Good Morning';
    if (hour >= 12 && hour < 17) {
      greeting = 'Good Afternoon';
    } else if (hour >= 17) {
      greeting = 'Good Evening';
    }

    return TodaySummary(
      completedTasksCount: 5,
      pendingTasksCount: 3,
      totalNotesCount: 12,
      greeting: greeting,
    );
  }
}
