import '../../domain/entities/auth_challenge.dart';

class AuthChallengeDto {
  const AuthChallengeDto({
    required this.id,
    required this.email,
    this.demoCode,
  });

  factory AuthChallengeDto.fromJson(Object? json, {required String email}) {
    if (json case {'challengeId': final String id} when id.trim().isNotEmpty) {
      return AuthChallengeDto(id: id, email: email);
    }
    throw const FormatException('Expected a non-empty challengeId.');
  }

  final String id;
  final String email;
  final String? demoCode;

  AuthChallenge toEntity() =>
      AuthChallenge(id: id, email: email, demoCode: demoCode);
}
