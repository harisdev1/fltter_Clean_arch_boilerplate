import 'package:equatable/equatable.dart';

import '../app_strings.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure() : super(AppStrings.serverError);
}

final class NetworkFailure extends Failure {
  const NetworkFailure() : super(AppStrings.networkError);
}

final class CacheFailure extends Failure {
  const CacheFailure() : super(AppStrings.cacheError);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure() : super(AppStrings.expiredSession);
}

final class InvalidCodeFailure extends Failure {
  const InvalidCodeFailure() : super(AppStrings.invalidCode);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure() : super(AppStrings.unexpectedError);
}

final class InvalidInputFailure extends Failure {
  const InvalidInputFailure(super.message);
}
