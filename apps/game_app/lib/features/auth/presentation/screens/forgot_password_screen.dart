import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _sent = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.authForgotPassword)),
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 420,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.registerEmailLabel,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !_sent,
                ),
                const SizedBox(height: AppSpacing.md),
                if (_sent)
                  Text(
                    l10n.authResetPasswordSent,
                    style: Theme.of(context).textTheme.bodyMedium,
                  )
                else
                  PrimaryButton(
                    label: l10n.commonContinue,
                    isLoading: _isSubmitting,
                    onPressed: () async {
                      setState(() => _isSubmitting = true);
                      await ref
                          .read(authRepositoryProvider)
                          .sendPasswordReset(_emailController.text.trim());
                      if (mounted) {
                        setState(() {
                          _isSubmitting = false;
                          _sent = true;
                        });
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
