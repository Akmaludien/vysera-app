import {
  localStorageSpaceRepository,
  GetSpacesUseCase,
  GetActiveSpaceUseCase,
  SetActiveSpaceUseCase,
  CreateSpaceUseCase,
  UpdateSpaceUseCase,
  DeleteSpaceUseCase
} from '../index.js';

/**
 * Global Active Space State Manager
 * Emits active space and spaces list changes across the app.
 */
export class SpaceContextManager {
  constructor() {
    this.repo = localStorageSpaceRepository;
    this.getSpacesUseCase = new GetSpacesUseCase(this.repo);
    this.getActiveSpaceUseCase = new GetActiveSpaceUseCase(this.repo);
    this.setActiveSpaceUseCase = new SetActiveSpaceUseCase(this.repo);
    this.createSpaceUseCase = new CreateSpaceUseCase(this.repo);
    this.updateSpaceUseCase = new UpdateSpaceUseCase(this.repo);
    this.deleteSpaceUseCase = new DeleteSpaceUseCase(this.repo);

    this.spaces = [];
    this.activeSpace = null;
    this.listeners = new Set();
  }

  async init() {
    await this.refresh();
  }

  async refresh() {
    const spacesRes = await this.getSpacesUseCase.execute();
    if (spacesRes.isSuccess) {
      this.spaces = spacesRes.value;
    }

    const activeRes = await this.getActiveSpaceUseCase.execute();
    if (activeRes.isSuccess && activeRes.value) {
      this.activeSpace = activeRes.value;
    } else if (this.spaces.length > 0) {
      this.activeSpace = this.spaces[0];
      await this.setActiveSpaceUseCase.execute(this.spaces[0].id);
    } else {
      this.activeSpace = null;
    }

    this.notify();
  }

  async setActiveSpace(spaceId) {
    const target = this.spaces.find((s) => s.id === spaceId);
    if (!target) return;
    this.activeSpace = target;
    await this.setActiveSpaceUseCase.execute(spaceId);
    this.notify();
  }

  async createSpace(spaceData) {
    const res = await this.createSpaceUseCase.execute(spaceData);
    if (res.isSuccess) {
      await this.refresh();
      await this.setActiveSpace(res.value.id);
    }
    return res;
  }

  async updateSpace(spaceData) {
    const res = await this.updateSpaceUseCase.execute(spaceData);
    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  async deleteSpace(id) {
    const res = await this.deleteSpaceUseCase.execute(id);
    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    // Trigger initial notification
    listener({ activeSpace: this.activeSpace, spaces: this.spaces });
    return () => this.listeners.delete(listener);
  }

  notify() {
    const state = { activeSpace: this.activeSpace, spaces: this.spaces };
    this.listeners.forEach((fn) => fn(state));
  }
}

export const spaceContextManager = new SpaceContextManager();
