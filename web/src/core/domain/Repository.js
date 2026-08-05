/**
 * Abstract Base Repository Interface
 * Defines basic CRUD operation signatures for all domain repositories.
 * When migrating to Flutter, these interfaces translate directly to `abstract class Repository<T>`.
 */
export class Repository {
  async getById(id) {
    throw new Error('Repository.getById() not implemented');
  }

  async getAll() {
    throw new Error('Repository.getAll() not implemented');
  }

  async save(entity) {
    throw new Error('Repository.save() not implemented');
  }

  async delete(id) {
    throw new Error('Repository.delete() not implemented');
  }
}
