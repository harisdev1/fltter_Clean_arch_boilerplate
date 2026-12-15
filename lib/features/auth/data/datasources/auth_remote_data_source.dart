import 'dart:math';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/env/env.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_challenge_dto.dart';

@lazySingleton
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client, this._config);
  final DioClient _client;
  final AppConfig _config;
  static const _demoCode = '123456';
  static const _challengeLifetime = Duration(minutes: 5);
  ({String id, String email, DateTime expires})? _pending;

  Future<AuthChallengeDto> requestCode(String email) async {
    if (_config.demoMode) {
      final id = _identifier();
      _pending = (
        id: id,
        email: email,
        expires: DateTime.now().add(_challengeLifetime),
      );
      return AuthChallengeDto(id, email, demoCode: _demoCode);
    }

    final json = await _post('/auth/challenge', {'email': email});
    if (json['challengeId'] is! String ||
        (json['challengeId'] as String).isEmpty) {
      throw const ServerException();
    }
    return AuthChallengeDto.fromJson(json, email);
  }

  Future<String> verifyCode(AuthChallengeDto challenge, String code) async {
    if (_config.demoMode) {
      final pending = _pending;
      if (pending == null ||
          pending.id != challenge.id ||
          pending.email != challenge.email ||
          !DateTime.now().isBefore(pending.expires) ||
          code != _demoCode) {
        throw const InvalidCodeException();
      }
      _pending = null;
      return 'demo:${_identifier()}';
    }

    final json = await _post('/auth/verify', {
      ...challenge.toJson(),
      'code': code,
    });
    final token = json['accessToken'];
    if (token is! String || token.isEmpty) throw const ServerException();
    return token;
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(extra: {'public': true}),
      );
      return response.data ?? (throw const ServerException());
    } on DioException catch (error) {
      final cause = error.error;
      throw cause is DataException ? cause : const UnexpectedException();
    }
  }

  String _identifier() {
    final random = Random.secure();
    return List.generate(
      24,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
  }
}
