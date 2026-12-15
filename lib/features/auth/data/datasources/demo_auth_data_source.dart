import 'dart:math';

import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../models/auth_challenge_dto.dart';
import '../models/auth_session_dto.dart';
import '../models/request_code_request_dto.dart';
import '../models/verify_code_request_dto.dart';

@lazySingleton
class DemoAuthDataSource {
  static const _demoCode = '123456';
  static const _challengeLifetime = Duration(minutes: 5);
  ({String id, String email, DateTime expires})? _pending;

  Future<AuthChallengeDto> requestCode(RequestCodeRequestDto request) async {
    final id = _identifier();
    _pending = (
      id: id,
      email: request.email,
      expires: DateTime.now().add(_challengeLifetime),
    );
    return AuthChallengeDto(id: id, email: request.email, demoCode: _demoCode);
  }

  Future<AuthSessionDto> verifyCode(VerifyCodeRequestDto request) async {
    final pending = _pending;
    if (pending == null ||
        pending.id != request.challengeId ||
        pending.email != request.email ||
        !DateTime.now().isBefore(pending.expires) ||
        request.code != _demoCode) {
      throw const InvalidCodeException();
    }
    _pending = null;
    return AuthSessionDto(accessToken: 'demo:${_identifier()}');
  }

  String _identifier() {
    final random = Random.secure();
    return List.generate(
      24,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
  }
}
