import { Entity } from '../Entity.js';

/**
 * ProductivityMetrics Domain Entity
 * Aggregated analytics and metrics summary across Spaces, Tasks, Notes, and Files.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class ProductivityMetricsEntity extends Entity {
  constructor({
    id = `metrics_${Date.now()}`,
    spaceId = null,
    totalTasks = 0,
    activeTasks = 0,
    completedTasks = 0,
    overdueTasks = 0,
    completedTodayTasks = 0,
    completionRate = 0,
    totalNotes = 0,
    totalFiles = 0,
    totalSizeBytes = 0,
    recentNotes = [],
    recentFiles = [],
    recentTasks = [],
    calculatedAt = new Date().toISOString(),
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    this.spaceId = spaceId;
    this.totalTasks = Number(totalTasks) || 0;
    this.activeTasks = Number(activeTasks) || 0;
    this.completedTasks = Number(completedTasks) || 0;
    this.overdueTasks = Number(overdueTasks) || 0;
    this.completedTodayTasks = Number(completedTodayTasks) || 0;
    this.completionRate = Number(completionRate) || 0;
    this.totalNotes = Number(totalNotes) || 0;
    this.totalFiles = Number(totalFiles) || 0;
    this.totalSizeBytes = Number(totalSizeBytes) || 0;
    this.recentNotes = Array.isArray(recentNotes) ? recentNotes : [];
    this.recentFiles = Array.isArray(recentFiles) ? recentFiles : [];
    this.recentTasks = Array.isArray(recentTasks) ? recentTasks : [];
    this.calculatedAt = calculatedAt;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      spaceId: this.spaceId,
      totalTasks: this.totalTasks,
      activeTasks: this.activeTasks,
      completedTasks: this.completedTasks,
      overdueTasks: this.overdueTasks,
      completedTodayTasks: this.completedTodayTasks,
      completionRate: this.completionRate,
      totalNotes: this.totalNotes,
      totalFiles: this.totalFiles,
      totalSizeBytes: this.totalSizeBytes,
      recentNotes: this.recentNotes,
      recentFiles: this.recentFiles,
      recentTasks: this.recentTasks,
      calculatedAt: this.calculatedAt
    };
  }
}
