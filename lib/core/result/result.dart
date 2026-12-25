import 'package:flutter/foundation.dart';

import '../errors/failure.dart';

/// Repository əməliyyatlarının nəticəsi: ya [Ok], ya da [Err].
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;

  T? get valueOrNull => switch (this) {
        Ok(:final value) => value,
        Err() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Ok() => null,
        Err(:final failure) => failure,
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Service çağırışını bükür: [AppException]-ı [Failure]-a çevirir.
Future<Result<T>> guard<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on AppException catch (e) {
    return Err(Failure(e.code, e.message, e.status));
  } catch (e, st) {
    debugPrint('Unexpected error: $e\n$st');
    return Err(Failure(FailureCode.unknown, e.toString()));
  }
}
