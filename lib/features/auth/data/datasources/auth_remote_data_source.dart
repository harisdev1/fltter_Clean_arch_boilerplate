import 'package:injectable/injectable.dart';

import '../../../../core/env/env.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_challenge_dto.dart';
import '../models/auth_session_dto.dart';
import '../models/request_code_request_dto.dart';
import '../models/verify_code_request_dto.dart';
import '../network/auth_endpoints.dart';
import 'demo_auth_data_source.dart';

@lazySingleton
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client, this._demo, this._config);

  final DioClient _client;
  final DemoAuthDataSource _demo;
  final AppConfig _config;

  Future<AuthChallengeDto> requestCode(RequestCodeRequestDto request) {
    if (_config.demoMode) return _demo.requestCode(request);
    return _client.request(
      method: HttpMethod.post,
      path: AuthEndpoints.requestCode,
      body: request.toJson(),
      requiresAuth: false,
      decode: (json) => AuthChallengeDto.fromJson(json, email: request.email),
    );
  }

  Future<AuthSessionDto> verifyCode(VerifyCodeRequestDto request) {
    if (_config.demoMode) return _demo.verifyCode(request);
    return _client.request(
      method: HttpMethod.post,
      path: AuthEndpoints.verifyCode,
      body: request.toJson(),
      requiresAuth: false,
      decode: AuthSessionDto.fromJson,
      mapStatusError: (status) =>
          status == 422 ? const InvalidCodeException() : null,
    );
  }
}
