import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_challenge.dart';
import '../../domain/usecases/request_code.dart';
import '../../domain/usecases/restore_session.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/verify_code.dart';

part 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._restore, this._request, this._verify, this._signOut)
    : super(const AuthRestoring());
  final RestoreSession _restore;
  final RequestCode _request;
  final VerifyCode _verify;
  final SignOut _signOut;

  Future<void> restore() async {
    final result = await _restore();
    if (isClosed) return;
    emit(
      result.match(
        (failure) => AuthSignedOut(failure: failure),
        (active) => active ? const AuthSignedIn() : const AuthSignedOut(),
      ),
    );
  }

  Future<void> requestCode(String email) async {
    if (state is! AuthSignedOut && state is! AuthCodeSent) return;
    final previous = state;
    emit(
      AuthRequesting(
        email,
        challenge: switch (previous) {
          AuthCodeSent(:final challenge) => challenge,
          _ => null,
        },
      ),
    );
    final result = await _request(email);
    if (isClosed) return;
    emit(
      result.match(
        (failure) => switch (previous) {
          AuthCodeSent(:final challenge) => AuthCodeSent(
            challenge,
            failure: failure,
          ),
          _ => AuthSignedOut(email: email, failure: failure),
        },
        AuthCodeSent.new,
      ),
    );
  }

  Future<void> verifyCode(String code) async {
    if (state case AuthCodeSent(:final challenge)) {
      emit(AuthVerifying(challenge));
      final result = await _verify(challenge, code);
      if (isClosed) return;
      emit(
        result.match(
          (failure) => AuthCodeSent(challenge, failure: failure),
          (_) => const AuthSignedIn(),
        ),
      );
    }
  }

  void changeEmail() {
    if (state case AuthCodeSent(:final challenge)) {
      emit(AuthSignedOut(email: challenge.email));
    }
  }

  Future<void> signOut() async {
    if (state is! AuthSignedIn) return;
    emit(const AuthSigningOut());
    final result = await _signOut();
    if (isClosed) return;
    emit(
      result.match(
        (failure) => AuthSignedIn(failure: failure),
        (_) => const AuthSignedOut(),
      ),
    );
  }
}
