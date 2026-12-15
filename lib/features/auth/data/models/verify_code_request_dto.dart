class VerifyCodeRequestDto {
  const VerifyCodeRequestDto({
    required this.challengeId,
    required this.email,
    required this.code,
  });

  final String challengeId;
  final String email;
  final String code;

  Map<String, Object?> toJson() => {
    'challengeId': challengeId,
    'email': email,
    'code': code,
  };
}
