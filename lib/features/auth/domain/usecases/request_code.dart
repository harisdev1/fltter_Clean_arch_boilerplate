import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_challenge.dart';
import '../repositories/auth_repository.dart';
import '../../../../core/app_strings.dart';

class RequestCode {
  const RequestCode(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, AuthChallenge>> call(String email) {
    final address = email.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)) {
      return Future.value(
        const Left(InvalidInputFailure(AppStrings.invalidEmail)),
      );
    }
    return _repository.requestCode(address);
  }
}
