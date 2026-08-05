class ScheduledTask {
  final String id;
  final String cronExpression;
  final String taskName;
  final bool isActive;

  ScheduledTask({
    required this.id,
    required this.cronExpression,
    required this.taskName,
    this.isActive = true,
  });
}

class CronTaskScheduler {
  final List<ScheduledTask> _scheduledTasks = [];

  void scheduleTask(ScheduledTask task) {
    _scheduledTasks.add(task);
  }

  List<ScheduledTask> get activeTasks => _scheduledTasks.where((t) => t.isActive).toList();
}
