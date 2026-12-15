import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_challenge.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, AuthChallenge>> requestCode(String email);
  Future<Either<Failure, Unit>> verifyCode(
    AuthChallenge challenge,
    String code,
  );
  Future<Either<Failure, bool>> restoreSession();
  Future<Either<Failure, Unit>> signOut();
}
