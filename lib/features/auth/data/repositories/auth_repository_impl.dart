import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/env/env.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_challenge.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_challenge_dto.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._local, this._config);
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final AppConfig _config;

  @override
  Future<Either<Failure, AuthChallenge>> requestCode(String email) =>
      _attempt(() async => (await _remote.requestCode(email)).toEntity());

  @override
  Future<Either<Failure, Unit>> verifyCode(
    AuthChallenge challenge,
    String code,
  ) => _attempt(() async {
    final token = await _remote.verifyCode(
      AuthChallengeDto(challenge.id, challenge.email),
      code,
    );
    await _local.writeToken(token);
    return unit;
  });

  @override
  Future<Either<Failure, bool>> restoreSession() => _attempt(() async {
    final token = await _local.readToken();
    if (token == null || token.isEmpty) return false;
    if (token.startsWith('demo:') == _config.demoMode) return true;
    await _local.clearToken();
    return false;
  });

  @override
  Future<Either<Failure, Unit>> signOut() => _attempt(() async {
    await _local.clearToken();
    return unit;
  });

  Future<Either<Failure, T>> _attempt<T>(Future<T> Function() call) =>
      TaskEither<Failure, T>.tryCatch(
        call,
        (error, _) => switch (error) {
          ServerException() => const ServerFailure(),
          NetworkException() => const NetworkFailure(),
          CacheException() => const CacheFailure(),
          UnauthorizedException() => const UnauthorizedFailure(),
          InvalidCodeException() => const InvalidCodeFailure(),
          _ => const UnexpectedFailure(),
        },
      ).run();
}
