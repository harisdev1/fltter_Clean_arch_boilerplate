import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app_strings.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_otp_field.dart';
import '../../domain/entities/auth_challenge.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_layout.dart';

class OtpPage extends StatelessWidget {
  const OtpPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) {
      final cubit = context.read<AuthCubit>();
      return switch (state) {
        AuthCodeSent(:final challenge, :final failure) => _OtpView(
          key: ValueKey((challenge.id, failure != null)),
          challenge: challenge,
          error: failure?.message,
          onVerify: cubit.verifyCode,
          onChangeEmail: cubit.changeEmail,
          onResend: () => cubit.requestCode(challenge.email),
        ),
        AuthRequesting(challenge: final challenge?) ||
        AuthVerifying(:final challenge) => _OtpView(challenge: challenge),
        AuthRestoring() ||
        AuthSignedOut() ||
        AuthRequesting() ||
        AuthSignedIn() ||
        AuthSigningOut() => const Scaffold(body: AppLoader()),
      };
    },
  );
}

class _OtpView extends StatelessWidget {
  const _OtpView({
    required this.challenge,
    this.error,
    this.onVerify,
    this.onChangeEmail,
    this.onResend,
    super.key,
  });

  final AuthChallenge challenge;
  final String? error;
  final ValueChanged<String>? onVerify;
  final VoidCallback? onChangeEmail;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final busy = onVerify == null;
    return AuthLayout(
      title: AppStrings.verifyEmail,
      subtitle: AppStrings.otpDescription(challenge.email),
      icon: Icons.password_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (challenge.demoCode case final code?) ...[
            Text(
              AppStrings.demoCode(code),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
          ],
          AppOtpField(enabled: !busy, onCompleted: onVerify),
          if (error case final message?) ...[
            const SizedBox(height: 12),
            AppErrorView(message),
          ],
          if (busy) const AppLoader(),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: onChangeEmail,
                child: const Text(AppStrings.changeEmail),
              ),
              TextButton(
                onPressed: onResend,
                child: const Text(AppStrings.resendCode),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
