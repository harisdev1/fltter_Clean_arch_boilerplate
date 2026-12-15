import '../../domain/entities/auth_challenge.dart';

class AuthChallengeDto {
  const AuthChallengeDto(this.id, this.email, {this.demoCode});
  factory AuthChallengeDto.fromJson(Map<String, dynamic> json, String email) =>
      AuthChallengeDto(json['challengeId'] as String, email);

  final String id;
  final String email;
  final String? demoCode;

  Map<String, dynamic> toJson() => {'challengeId': id, 'email': email};
  AuthChallenge toEntity() =>
      AuthChallenge(id: id, email: email, demoCode: demoCode);
}
