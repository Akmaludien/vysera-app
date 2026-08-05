import {
  localStorageSettingsRepository,
  GetSettingsUseCase,
  UpdateSettingsUseCase
} from '../index.js';

export class SettingsContextManager {
  constructor() {
    this.repo = localStorageSettingsRepository;
    this.getUseCase = new GetSettingsUseCase(this.repo);
    this.updateUseCase = new UpdateSettingsUseCase(this.repo);

    this.settings = null;
    this.listeners = new Set();
  }

  async init() {
    const res = await this.getUseCase.execute();
    if (res.isSuccess) {
      this.settings = res.value;
    }
    this.notify();
  }

  async updateSettings(partialData) {
    if (!this.settings) return;

    const updatedData = {
      ...this.settings.toJSON(),
      ...partialData
    };

    const res = await this.updateUseCase.execute(updatedData);
    if (res.isSuccess) {
      this.settings = res.value;
      this.notify();
    }
    return res;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    listener({ settings: this.settings });
    return () => this.listeners.delete(listener);
  }

  notify() {
    const state = { settings: this.settings };
    this.listeners.forEach((fn) => fn(state));
  }
}

export const settingsContextManager = new SettingsContextManager();
