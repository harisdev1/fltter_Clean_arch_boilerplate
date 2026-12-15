class RequestCodeRequestDto {
  const RequestCodeRequestDto({required this.email});

  final String email;

  Map<String, Object?> toJson() => {'email': email};
}
