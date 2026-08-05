import { Repository } from '../Repository.js';

/**
 * Profile Repository Abstract Interface
 */
export class ProfileRepository extends Repository {
  async getProfile() {
    throw new Error('ProfileRepository.getProfile() not implemented');
  }

  async updateProfile(profileEntity) {
    throw new Error('ProfileRepository.updateProfile() not implemented');
  }
}
