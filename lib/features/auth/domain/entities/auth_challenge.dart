import 'package:equatable/equatable.dart';

class AuthChallenge extends Equatable {
  const AuthChallenge({required this.id, required this.email, this.demoCode});
  final String id;
  final String email;
  final String? demoCode;

  @override
  List<Object?> get props => [id, email, demoCode];
}
