import { ProductivityMetricsEntity } from '../entities/ProductivityMetricsEntity.js';

/**
 * ProductivityService Domain Service
 * Pure framework-agnostic engine calculating productivity analytics across modules.
 */
export class ProductivityService {
  /**
   * Calculates productivity metrics for a given space context
   * @param {string|null} spaceId
   * @param {Array<TaskEntity>} tasks
   * @param {Array<NoteEntity>} notes
   * @param {Array<FileEntity>} files
   */
  static calculateMetrics(spaceId, tasks = [], notes = [], files = []) {
    const spaceTasks = spaceId ? tasks.filter((t) => t.spaceId === spaceId) : tasks;
    const spaceNotes = spaceId ? notes.filter((n) => n.spaceId === spaceId) : notes;
    const spaceFiles = spaceId ? files.filter((f) => f.spaceId === spaceId) : files;

    const totalTasks = spaceTasks.length;
    const completedTasks = spaceTasks.filter((t) => t.status === 'completed').length;
    const activeTasks = totalTasks - completedTasks;

    const todayStr = new Date().toISOString().split('T')[0];
    const overdueTasks = spaceTasks.filter(
      (t) => t.status !== 'completed' && t.dueDate && t.dueDate < todayStr
    ).length;

    const completedTodayTasks = spaceTasks.filter(
      (t) => t.status === 'completed' && t.updatedAt.startsWith(todayStr)
    ).length;

    const completionRate = totalTasks > 0 ? Math.round((completedTasks / totalTasks) * 100) : 0;

    const totalNotes = spaceNotes.length;
    const totalFiles = spaceFiles.length;
    const totalSizeBytes = spaceFiles.reduce((acc, f) => acc + (f.sizeBytes || 0), 0);

    // Recent items
    const recentNotes = [...spaceNotes]
      .sort((a, b) => new Date(b.updatedAt) - new Date(a.updatedAt))
      .slice(0, 3)
      .map((n) => ({ id: n.id, title: n.title, updatedAt: n.updatedAt }));

    const recentFiles = [...spaceFiles]
      .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt))
      .slice(0, 3)
      .map((f) => ({ id: f.id, name: f.name, sizeBytes: f.sizeBytes, extension: f.extension }));

    const recentTasks = [...spaceTasks]
      .filter((t) => t.status !== 'completed')
      .sort((a, b) => (b.priority === 'urgent' ? 1 : 0) - (a.priority === 'urgent' ? 1 : 0))
      .slice(0, 3)
      .map((t) => ({ id: t.id, title: t.title, priority: t.priority, dueDate: t.dueDate }));

    return new ProductivityMetricsEntity({
      spaceId,
      totalTasks,
      activeTasks,
      completedTasks,
      overdueTasks,
      completedTodayTasks,
      completionRate,
      totalNotes,
      totalFiles,
      totalSizeBytes,
      recentNotes,
      recentFiles,
      recentTasks,
      calculatedAt: new Date().toISOString()
    });
  }
}
