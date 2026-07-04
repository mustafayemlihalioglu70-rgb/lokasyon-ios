import '../errors/failures.dart';

sealed class Result<S, E extends Failure> {
  const Result();

  bool get isSuccess => this is Success<S, E>;
  bool get isFailure => this is FailureResult<S, E>;

  S? get value => (this is Success<S, E>) ? (this as Success<S, E>).data : null;
  E? get failure => (this is FailureResult<S, E>) ? (this as FailureResult<S, E>).error : null;

  T fold<T>({
    required T Function(S data) onSuccess,
    required T Function(E error) onFailure,
  }) {
    if (this is Success<S, E>) {
      return onSuccess((this as Success<S, E>).data);
    } else {
      return onFailure((this as FailureResult<S, E>).error);
    }
  }
}

class Success<S, E extends Failure> extends Result<S, E> {
  final S data;
  const Success(this.data);
}

class FailureResult<S, E extends Failure> extends Result<S, E> {
  final E error;
  const FailureResult(this.error);
}
