import 'package:flutter/material.dart';

import 'app_button.dart';
import '../app_strings.dart';

class AppErrorView extends StatelessWidget {
  const AppErrorView(this.message, {this.onRetry, super.key});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      if (onRetry != null) ...[
        const SizedBox(height: 12),
        AppButton(label: AppStrings.retry, onPressed: onRetry),
      ],
    ],
  );
}
