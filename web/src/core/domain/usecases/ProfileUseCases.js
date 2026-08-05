import { UseCase } from '../UseCase.js';
import { ProfileEntity } from '../entities/ProfileEntity.js';

export class UpdateProfileUseCase extends UseCase {
  constructor(profileRepository) {
    super();
    this.profileRepository = profileRepository;
  }

  async execute(profileData) {
    return this.runSafe(async () => {
      const profile = new ProfileEntity({
        ...profileData,
        updatedAt: new Date().toISOString()
      });
      return await this.profileRepository.updateProfile(profile);
    });
  }
}
