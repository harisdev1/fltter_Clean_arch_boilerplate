import '../app_strings.dart';
import 'regular_expressions.dart';

abstract final class AppValidators {
  static const otpLength = 6;

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    return RegularExpressions.email.hasMatch(email)
        ? null
        : AppStrings.invalidEmail;
  }

  static String? otp(String? value) {
    if (value == null ||
        value.length != otpLength ||
        !RegularExpressions.digits.hasMatch(value)) {
      return AppStrings.shortCode;
    }
    return null;
  }
}
