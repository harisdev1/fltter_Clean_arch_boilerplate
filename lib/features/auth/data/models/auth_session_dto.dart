class AuthSessionDto {
  const AuthSessionDto({required this.accessToken});

  factory AuthSessionDto.fromJson(Object? json) {
    if (json case {'accessToken': final String token}
        when token.trim().isNotEmpty) {
      return AuthSessionDto(accessToken: token);
    }
    throw const FormatException('Expected a non-empty accessToken.');
  }

  final String accessToken;
}
