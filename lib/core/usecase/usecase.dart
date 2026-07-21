import 'package:team_workspace/core/result/result.dart';

abstract class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// Marker type for use cases that don't require input parameters.
class NoParams {
  const NoParams();
}
