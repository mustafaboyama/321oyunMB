import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({required this.onSignedIn, super.key});

  final VoidCallback onSignedIn;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessageKey;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_identifierController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _errorMessageKey = 'error.validation');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessageKey = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signInWithIdentifier(
            identifier: _identifierController.text.trim(),
            password: _passwordController.text,
          );
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.signInCompleted(method: 'identifier'));
      if (mounted) widget.onSignedIn();
    } on AuthRepositoryException catch (e) {
      setState(() {
        _errorMessageKey = ref
            .read(failureMessageMapperProvider)
            .messageKeyFor(e.failure);
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _signInWithSocial(
    Future<AuthResult> Function() signIn,
    String method,
  ) async {
    setState(() {
      _isSubmitting = true;
      _errorMessageKey = null;
    });
    try {
      await signIn();
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.signInCompleted(method: method));
      if (mounted) widget.onSignedIn();
    } on AuthRepositoryException catch (e) {
      setState(() {
        _errorMessageKey = ref
            .read(failureMessageMapperProvider)
            .messageKeyFor(e.failure);
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authRepository = ref.read(authRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.welcomeSignIn)),
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 420,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.authIdentifierLabel,
                  controller: _identifierController,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l10n.authPasswordLabel,
                  controller: _passwordController,
                  obscureText: true,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextActionButton(
                    label: l10n.authForgotPassword,
                    onPressed: () => context.push('/forgot-password'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_errorMessageKey != null) ...[
                  ErrorStateView(
                    message: _mapErrorKey(l10n, _errorMessageKey!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                PrimaryButton(
                  label: l10n.authSignInSubmit,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                const _Divider(),
                const SizedBox(height: AppSpacing.lg),
                SecondaryButton(
                  label: l10n.authSignInWithGoogle,
                  onPressed: () => _signInWithSocial(
                    authRepository.signInWithGoogle,
                    'google',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  label: l10n.authSignInWithApple,
                  onPressed: () => _signInWithSocial(
                    authRepository.signInWithApple,
                    'apple',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _mapErrorKey(AppLocalizations l10n, String key) => switch (key) {
    'error.network' => l10n.errorNetwork,
    'error.offline' => l10n.errorOffline,
    'error.auth' => l10n.errorAuth,
    'error.validation' => l10n.errorValidation,
    'error.authorization' => l10n.errorAuthorization,
    'error.notFound' => l10n.errorNotFound,
    'error.conflict' => l10n.errorConflict,
    'error.rateLimit' => l10n.errorRateLimit,
    'error.server' => l10n.errorServer,
    _ => l10n.errorUnknown,
  };
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Divider(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ],
  );
}
