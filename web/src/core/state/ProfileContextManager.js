import {
  localStorageProfileRepository,
  GetProfileSummaryUseCase,
  UpdateProfileUseCase,
  spaceContextManager
} from '../index.js';

export class ProfileContextManager {
  constructor() {
    this.repo = localStorageProfileRepository;
    this.getSummaryUseCase = new GetProfileSummaryUseCase();
    this.updateProfileUseCase = new UpdateProfileUseCase(this.repo);

    this.profileSummary = null;
    this.listeners = new Set();
  }

  async init() {
    spaceContextManager.subscribe(() => {
      this.refresh();
    });
    await this.refresh();
  }

  async refresh() {
    const res = await this.getSummaryUseCase.execute();
    if (res.isSuccess) {
      this.profileSummary = res.value;
    }
    this.notify();
  }

  async updateProfile(partialData) {
    if (!this.profileSummary || !this.profileSummary.profile) return;

    const updatedData = {
      ...this.profileSummary.profile.toJSON(),
      ...partialData
    };

    const res = await this.updateProfileUseCase.execute(updatedData);
    if (res.isSuccess) {
      await this.refresh();
    }
    return res;
  }

  subscribe(listener) {
    this.listeners.add(listener);
    listener({ profileSummary: this.profileSummary });
    return () => this.listeners.delete(listener);
  }

  notify() {
    const state = { profileSummary: this.profileSummary };
    this.listeners.forEach((fn) => fn(state));
  }
}

export const profileContextManager = new ProfileContextManager();
