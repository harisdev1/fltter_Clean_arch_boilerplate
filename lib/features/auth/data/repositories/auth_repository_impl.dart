import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/env/env.dart';
import '../../../../core/error/exception_to_failure_mapper.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_challenge.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/request_code_request_dto.dart';
import '../models/verify_code_request_dto.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._local, this._config);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final AppConfig _config;

  @override
  Future<Either<Failure, AuthChallenge>> requestCode(String email) async {
    try {
      final request = RequestCodeRequestDto(email: email);
      final challenge = await _remote.requestCode(request);
      return Right(challenge.toEntity());
    } on DataException catch (error) {
      return Left(ExceptionToFailureMapper.map(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> verifyCode(
    AuthChallenge challenge,
    String code,
  ) async {
    try {
      final request = VerifyCodeRequestDto(
        challengeId: challenge.id,
        email: challenge.email,
        code: code,
      );
      final session = await _remote.verifyCode(request);
      await _local.writeToken(session.accessToken);
      return const Right(unit);
    } on DataException catch (error) {
      return Left(ExceptionToFailureMapper.map(error));
    }
  }

  @override
  Future<Either<Failure, bool>> restoreSession() async {
    try {
      final token = await _local.readToken();
      if (token == null || token.isEmpty) return const Right(false);
      if (token.startsWith('demo:') == _config.demoMode) {
        return const Right(true);
      }

      await _local.clearToken();
      return const Right(false);
    } on DataException catch (error) {
      return Left(ExceptionToFailureMapper.map(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _local.clearToken();
      return const Right(unit);
    } on DataException catch (error) {
      return Left(ExceptionToFailureMapper.map(error));
    }
  }
}
