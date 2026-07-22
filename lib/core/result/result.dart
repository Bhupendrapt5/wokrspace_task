import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/core/result/failure.dart';

part 'result.freezed.dart';

@freezed
sealed class Result<T> with _$Result<T> {
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Failure failure) = ResultFailure<T>;
}

typedef FutureResult<T> = Future<Result<T>>;
