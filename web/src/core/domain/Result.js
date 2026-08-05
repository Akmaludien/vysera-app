/**
 * Functional Result Pattern for Clean Architecture
 * Mirrors Dart fpdart / Either<Failure, Success> pattern.
 * Prevents throwing runtime errors up the stack and enforces explicit error handling.
 */
export class Result {
  constructor(isSuccess, value, error) {
    this.isSuccess = isSuccess;
    this.isFailure = !isSuccess;
    this.value = value;
    this.error = error;
    Object.freeze(this);
  }

  static ok(value) {
    return new Result(true, value, null);
  }

  static fail(error) {
    return new Result(false, null, error);
  }

  match({ onSuccess, onFailure }) {
    if (this.isSuccess) {
      return onSuccess ? onSuccess(this.value) : this.value;
    } else {
      return onFailure ? onFailure(this.error) : this.error;
    }
  }

  getOrThrow() {
    if (this.isFailure) {
      throw new Error(typeof this.error === 'string' ? this.error : JSON.stringify(this.error));
    }
    return this.value;
  }

  getOrElse(fallback) {
    return this.isSuccess ? this.value : fallback;
  }
}
