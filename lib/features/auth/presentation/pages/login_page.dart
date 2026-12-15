import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app_strings.dart';
import '../../../../core/validation/app_validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_input_formatters.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_layout.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({this.emailValidator = AppValidators.email, super.key});

  final FormFieldValidator<String> emailValidator;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) {
      final requestCode = context.read<AuthCubit>().requestCode;
      return switch (state) {
        AuthSignedOut(:final email, :final failure) => _LoginView(
          initialEmail: email,
          error: failure?.message,
          emailValidator: emailValidator,
          onSubmit: requestCode,
        ),
        AuthRequesting(:final email, challenge: null) => _LoginView(
          initialEmail: email,
          busy: true,
          emailValidator: emailValidator,
          onSubmit: requestCode,
        ),
        AuthRestoring() ||
        AuthRequesting() ||
        AuthVerifying() ||
        AuthCodeSent() ||
        AuthSignedIn() ||
        AuthSigningOut() => const Scaffold(body: AppLoader()),
      };
    },
  );
}

class _LoginView extends StatefulWidget {
  const _LoginView({
    required this.initialEmail,
    required this.emailValidator,
    required this.onSubmit,
    this.error,
    this.busy = false,
  });

  final String initialEmail;
  final FormFieldValidator<String> emailValidator;
  final ValueChanged<String> onSubmit;
  final String? error;
  final bool busy;

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.busy || _formKey.currentState?.validate() != true) return;
    widget.onSubmit(_email.text);
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: AppStrings.signIn,
    subtitle: AppStrings.loginDescription,
    icon: Icons.mail_outline_rounded,
    child: Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: AppStrings.emailAddress,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: widget.emailValidator,
            inputFormatters: AppInputFormatters.email,
            autofillHints: const [AutofillHints.email],
            enabled: !widget.busy,
            onSubmitted: (_) => _submit(),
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
    ),
  );
}
