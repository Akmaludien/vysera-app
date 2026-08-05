import {
  localStorageCalendarRepository,
  GetCalendarTimelineUseCase,
  CreateCalendarEventUseCase,
  UpdateCalendarEventUseCase,
  DeleteCalendarEventUseCase,
  spaceContextManager
} from '../index.js';

export class CalendarContextManager {
  constructor() {
    this.repo = localStorageCalendarRepository;
    this.getTimelineUseCase = new GetCalendarTimelineUseCase();
    this.createEventUseCase = new CreateCalendarEventUseCase(this.repo);
    this.updateEventUseCase = new UpdateCalendarEventUseCase(this.repo);
    this.deleteEventUseCase = new DeleteCalendarEventUseCase(this.repo);

    this.viewMode = 'agenda'; // 'day' | 'week' | 'month' | 'agenda' | 'today'
    this.targetDate = new Date();
    this.timelineItems = [];
    this.listeners = new Set();
  }

  async init() {
    spaceContextManager.subscribe(() => {
      this.refresh();
    });
    await this.refresh();
  }

  setViewMode(mode) {
    if (['day', 'week', 'month', 'agenda', 'today'].includes(mode)) {
      this.viewMode = mode;
      this.refresh();
    }
  }

  setTargetDate(date) {
    this.targetDate = new Date(date);
    this.refresh();
  }

  async refresh() {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;

    const res = await this.getTimelineUseCase.execute({
      spaceId,
      viewMode: this.viewMode,
      targetDate: this.targetDate
    });

    if (res.isSuccess) {
      this.timelineItems = res.value;
    } else {
      this.timelineItems = [];
    }

    this.notify();
  }

  async createEvent(data) {
    const activeSpace = spaceContextManager.activeSpace;
    const spaceId = activeSpace ? activeSpace.id : null;
    const res = await this.createEventUseCase.execute({ ...data, spaceId });

    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  async updateEvent(data) {
    const res = await this.updateEventUseCase.execute(data);
    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  async deleteEvent(id) {
    const res = await this.deleteEventUseCase.execute(id);
    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    listener({
      viewMode: this.viewMode,
      targetDate: this.targetDate,
      timelineItems: this.timelineItems
    });
    return () => this.listeners.delete(listener);
  }

  notify() {
    const state = {
      viewMode: this.viewMode,
      targetDate: this.targetDate,
      timelineItems: this.timelineItems
    };
    this.listeners.forEach((fn) => fn(state));
  }
}

export const calendarContextManager = new CalendarContextManager();
