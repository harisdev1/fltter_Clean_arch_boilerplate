import 'package:flutter/services.dart';

import '../validation/app_validators.dart';

abstract final class AppInputFormatters {
  static final email = List<TextInputFormatter>.unmodifiable([
    FilteringTextInputFormatter.singleLineFormatter,
  ]);

  static final otp = List<TextInputFormatter>.unmodifiable([
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(AppValidators.otpLength),
  ]);
}
