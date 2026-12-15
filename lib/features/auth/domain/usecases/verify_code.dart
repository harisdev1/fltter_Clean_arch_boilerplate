import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_challenge.dart';
import '../repositories/auth_repository.dart';
import '../../../../core/app_strings.dart';

class VerifyCode {
  const VerifyCode(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call(AuthChallenge challenge, String code) {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      return Future.value(
        const Left(InvalidInputFailure(AppStrings.shortCode)),
      );
    }
    return _repository.verifyCode(challenge, code);
  }
}
