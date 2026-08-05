import { Repository } from '../Repository.js';

/**
 * Space Repository Abstract Interface
 */
export class SpaceRepository extends Repository {
  async getSpaces() {
    throw new Error('SpaceRepository.getSpaces() not implemented');
  }

  async getSpaceById(id) {
    throw new Error('SpaceRepository.getSpaceById() not implemented');
  }

  async createSpace(spaceEntity) {
    throw new Error('SpaceRepository.createSpace() not implemented');
  }

  async updateSpace(spaceEntity) {
    throw new Error('SpaceRepository.updateSpace() not implemented');
  }

  async deleteSpace(id) {
    throw new Error('SpaceRepository.deleteSpace() not implemented');
  }

  async getActiveSpaceId() {
    throw new Error('SpaceRepository.getActiveSpaceId() not implemented');
  }

  async setActiveSpaceId(id) {
    throw new Error('SpaceRepository.setActiveSpaceId() not implemented');
  }
}
