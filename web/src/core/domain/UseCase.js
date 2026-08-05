import { Result } from './Result.js';

/**
 * Abstract UseCase Contract
 * Every business operation implements UseCase<Params, Output>.
 * Method `execute(params)` returns a Promise<Result<Output, Error>>.
 */
export class UseCase {
  async execute(params) {
    throw new Error('Method execute() must be implemented by subclass UseCase');
  }

  // Utility helper for safe execution
  async runSafe(fn) {
    try {
      const data = await fn();
      return Result.ok(data);
    } catch (error) {
      return Result.fail(error.message || error);
    }
  }
}
