import 'package:flutter/material.dart';

import '../../tokens/app_spacing.dart';
import '../buttons.dart';

/// [message] and [retryLabel] must already be localized, user-safe strings
/// — this package has no access to an app's ARB files, so it never
/// hardcodes user-visible text itself (see `app_core`'s
/// `FailureMessageMapper`, which maps a `Failure` to a message key rather
/// than exposing raw technical detail).
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    required this.message,
    this.onRetry,
    this.retryLabel,
    super.key,
  }) : assert(
         onRetry == null || retryLabel != null,
         'retryLabel is required whenever onRetry is provided',
       );

  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: retryLabel!, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
