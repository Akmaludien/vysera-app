import { Repository } from '../Repository.js';

/**
 * Capture Repository Abstract Interface
 */
export class CaptureRepository extends Repository {
  async getCaptures() {
    throw new Error('CaptureRepository.getCaptures() not implemented');
  }

  async createCapture(captureEntity) {
    throw new Error('CaptureRepository.createCapture() not implemented');
  }

  async deleteCapture(id) {
    throw new Error('CaptureRepository.deleteCapture() not implemented');
  }
}
