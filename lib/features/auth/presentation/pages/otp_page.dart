import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_otp_field.dart';
import '../../domain/entities/auth_challenge.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_layout.dart';
import '../../../../core/app_strings.dart';

class OtpPage extends StatelessWidget {
  const OtpPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => switch (state) {
      AuthCodeSent(:final challenge, :final failure) => _CodeForm(
        challenge: challenge,
        error: failure?.message,
        key: ValueKey((challenge.id, failure != null)),
      ),
      AuthRequesting(challenge: final challenge?) ||
      AuthVerifying(
        :final challenge,
      ) => _CodeForm(challenge: challenge, busy: true),
      AuthRestoring() ||
      AuthSignedOut() ||
      AuthRequesting() ||
      AuthSignedIn() ||
      AuthSigningOut() => const Scaffold(body: AppLoader()),
    },
  );
}

class _CodeForm extends StatelessWidget {
  const _CodeForm({
    required this.challenge,
    this.error,
    this.busy = false,
    super.key,
  });
  final AuthChallenge challenge;
  final String? error;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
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
          AppOtpField(enabled: !busy, onCompleted: cubit.verifyCode),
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
                onPressed: busy ? null : cubit.changeEmail,
                child: const Text(AppStrings.changeEmail),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => cubit.requestCode(challenge.email),
                child: const Text(AppStrings.resendCode),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
