import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/validation/app_validators.dart';
import '../entities/auth_challenge.dart';
import '../repositories/auth_repository.dart';

class VerifyCode {
  const VerifyCode(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call(
    AuthChallenge challenge,
    String code,
  ) async {
    final error = AppValidators.otp(code);
    if (error != null) return Left(InvalidInputFailure(error));
    return _repository.verifyCode(challenge, code);
  }
}
