import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/validation/app_validators.dart';
import '../entities/auth_challenge.dart';
import '../repositories/auth_repository.dart';

class RequestCode {
  const RequestCode(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, AuthChallenge>> call(String email) async {
    final address = email.trim().toLowerCase();
    final error = AppValidators.email(address);
    if (error != null) return Left(InvalidInputFailure(error));
    return _repository.requestCode(address);
  }
}
