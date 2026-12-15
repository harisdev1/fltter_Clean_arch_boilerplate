part of 'auth_cubit.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

final class AuthRestoring extends AuthState {
  const AuthRestoring();
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.email = '', this.failure});
  final String email;
  final Failure? failure;
  @override
  List<Object?> get props => [email, failure];
}

final class AuthRequesting extends AuthState {
  const AuthRequesting(this.email, {this.challenge});
  final String email;
  final AuthChallenge? challenge;
  @override
  List<Object?> get props => [email, challenge];
}

final class AuthCodeSent extends AuthState {
  const AuthCodeSent(this.challenge, {this.failure});
  final AuthChallenge challenge;
  final Failure? failure;
  @override
  List<Object?> get props => [challenge, failure];
}

final class AuthVerifying extends AuthState {
  const AuthVerifying(this.challenge);
  final AuthChallenge challenge;
  @override
  List<Object?> get props => [challenge];
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn({this.failure});
  final Failure? failure;
  @override
  List<Object?> get props => [failure];
}

final class AuthSigningOut extends AuthState {
  const AuthSigningOut();
}
