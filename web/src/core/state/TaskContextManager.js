import {
  localStorageTaskRepository,
  GetTasksUseCase,
  CreateTaskUseCase,
  UpdateTaskUseCase,
  DeleteTaskUseCase,
  spaceContextManager
} from '../index.js';

export class TaskContextManager {
  constructor() {
    this.repo = localStorageTaskRepository;
    this.getTasksUseCase = new GetTasksUseCase(this.repo);
    this.createTaskUseCase = new CreateTaskUseCase(this.repo);
    this.updateTaskUseCase = new UpdateTaskUseCase(this.repo);
    this.deleteTaskUseCase = new DeleteTaskUseCase(this.repo);

    this.tasks = [];
    this.activeTask = null;
    this.listeners = new Set();
  }

  async init() {
    spaceContextManager.subscribe(() => {
      this.refresh();
    });
    await this.refresh();
  }

  async refresh() {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;

    const res = await this.getTasksUseCase.execute(spaceId);
    if (res.isSuccess) {
      this.tasks = res.value;
    } else {
      this.tasks = [];
    }

    if (this.tasks.length > 0) {
      if (!this.activeTask || !this.tasks.some((t) => t.id === this.activeTask.id)) {
        this.activeTask = this.tasks[0];
      }
    } else {
      this.activeTask = null;
    }

    this.notify();
  }

  setActiveTask(taskId) {
    const target = this.tasks.find((t) => t.id === taskId);
    if (target) {
      this.activeTask = target;
      this.notify();
    }
  }

  async createTask(data) {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;
    const res = await this.createTaskUseCase.execute({ ...data, spaceId });

    if (res.isSuccess) {
      await this.refresh();
      this.setActiveTask(res.value.id);
    }
    return res;
  }

  async updateTask(data) {
    const res = await this.updateTaskUseCase.execute(data);
    if (res.isSuccess) {
      await this.refresh();
      this.setActiveTask(res.value.id);
    }
    return res;
  }

  async toggleTaskStatus(taskId) {
    const task = this.tasks.find((t) => t.id === taskId);
    if (!task) return;

    const nextStatusMap = {
      todo: 'in_progress',
      in_progress: 'completed',
      completed: 'todo'
    };

    const nextStatus = nextStatusMap[task.status] || 'todo';
    return await this.updateTask({
      ...task.toJSON(),
      status: nextStatus
    });
  }

  async toggleSubtask(taskId, subtaskId) {
    const task = this.tasks.find((t) => t.id === taskId);
    if (!task) return;

    const updatedSubtasks = task.subtasks.map((st) =>
      st.id === subtaskId ? { ...st, completed: !st.completed } : st
    );

    return await this.updateTask({
      ...task.toJSON(),
      subtasks: updatedSubtasks
    });
  }

  async deleteTask(id) {
    const res = await this.deleteTaskUseCase.execute(id);
    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    listener({ activeTask: this.activeTask, tasks: this.tasks });
    return () => this.listeners.delete(listener);
  }

  notify() {
    const state = { activeTask: this.activeTask, tasks: this.tasks };
    this.listeners.forEach((fn) => fn(state));
  }
}

export const taskContextManager = new TaskContextManager();
