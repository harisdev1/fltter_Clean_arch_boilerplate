import 'exceptions.dart';
import 'failures.dart';

abstract final class ExceptionToFailureMapper {
  static Failure map(DataException exception) => switch (exception) {
    ServerException() => const ServerFailure(),
    NetworkException() => const NetworkFailure(),
    CacheException() => const CacheFailure(),
    UnauthorizedException() => const UnauthorizedFailure(),
    InvalidCodeException() => const InvalidCodeFailure(),
    UnexpectedException() => const UnexpectedFailure(),
  };
}
