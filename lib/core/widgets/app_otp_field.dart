import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../app_strings.dart';
import '../validation/app_validators.dart';
import 'app_input_formatters.dart';

class AppOtpField extends StatelessWidget {
  const AppOtpField({this.onCompleted, this.enabled = true, super.key});
  final ValueChanged<String>? onCompleted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PinInput(
      length: AppValidators.otpLength,
      enabled: enabled,
      autoFocus: false,
      enableHapticFeedback: false,
      enableAutofill: true,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: AppInputFormatters.otp,
      semanticLabel: AppStrings.otpSemantics,
      onCompleted: onCompleted,
      builder: (context, cells) => Row(
        children: [
          for (final cell in cells)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w.clamp(3.0, 5.0)),
                child: Container(
                  height: 52.h.clamp(46.0, 62.0),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(10.r.clamp(8.0, 15.0)),
                    border: Border.all(
                      color: cell.isFocused
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    cell.character ?? '',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
