import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_layout.dart';
import '../../../../core/app_strings.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => switch (state) {
      AuthSignedOut(:final email, :final failure) => _EmailForm(
        initialEmail: email,
        error: failure?.message,
      ),
      AuthRequesting(:final email, challenge: null) => _EmailForm(
        initialEmail: email,
        busy: true,
      ),
      AuthRestoring() ||
      AuthRequesting() ||
      AuthVerifying() ||
      AuthCodeSent() ||
      AuthSignedIn() ||
      AuthSigningOut() => const Scaffold(body: AppLoader()),
    },
  );
}

class _EmailForm extends StatefulWidget {
  const _EmailForm({required this.initialEmail, this.error, this.busy = false});
  final String initialEmail;
  final String? error;
  final bool busy;

  @override
  State<_EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends State<_EmailForm> {
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() => context.read<AuthCubit>().requestCode(_email.text);

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: AppStrings.signIn,
    subtitle: AppStrings.loginDescription,
    icon: Icons.mail_outline_rounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: AppStrings.emailAddress,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          enabled: !widget.busy,
          onSubmitted: widget.busy ? null : (_) => _submit(),
        ),
        if (widget.error case final error?) ...[
          const SizedBox(height: 12),
          AppErrorView(error),
        ],
        const SizedBox(height: 16),
        AppButton(
          label: widget.busy
              ? AppStrings.sendingCode
              : AppStrings.continueWithEmail,
          icon: Icons.arrow_forward_rounded,
          onPressed: widget.busy ? null : _submit,
        ),
      ],
    ),
  );
}
