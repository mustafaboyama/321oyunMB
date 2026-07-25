import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';

enum _BiometricAvailability { checking, unavailable, available }

/// Which action is currently in flight, if any — drives which button shows
/// a spinner (that one) versus which are merely disabled (every other
/// one), so a slow request can't be triggered twice from two different
/// buttons at once.
enum _SubmittingAction { none, password, biometric, google, apple }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({required this.onSignedIn, super.key});

  final VoidCallback onSignedIn;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  _SubmittingAction _submitting = _SubmittingAction.none;
  String? _errorMessageKey;

  _BiometricAvailability _biometricAvailability =
      _BiometricAvailability.checking;

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isSubmitting => _submitting != _SubmittingAction.none;

  /// The biometric quick sign-in button only ever appears when all three
  /// hold: the device itself supports biometrics, the user previously
  /// opted in (see [_maybeOfferBiometricEnrollment]), and a still-valid
  /// remembered session actually exists to unlock — spec: "yalnızca
  /// kullanıcı daha önce normal şekilde başarılı giriş yaptıysa ve güvenli
  /// oturum bilgisi varsa etkinleşsin."
  Future<void> _checkBiometricAvailability() async {
    final authRepository = ref.read(authRepositoryProvider);
    final biometrics = ref.read(biometricAuthenticatorProvider);

    final enabled = await authRepository.isBiometricLoginEnabled();
    final capability = enabled
        ? await biometrics.checkCapability()
        : BiometricCapability.unsupported;

    if (!mounted) return;
    setState(() {
      _biometricAvailability = capability == BiometricCapability.available
          ? _BiometricAvailability.available
          : _BiometricAvailability.unavailable;
    });
  }

  Future<void> _submit() async {
    if (_identifierController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _errorMessageKey = 'error.validation');
      return;
    }
    setState(() {
      _submitting = _SubmittingAction.password;
      _errorMessageKey = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signInWithIdentifier(
            identifier: _identifierController.text.trim(),
            password: _passwordController.text,
            rememberMe: _rememberMe,
          );
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.signInCompleted(method: 'identifier'));
      if (mounted) await _maybeOfferBiometricEnrollment();
      if (mounted) widget.onSignedIn();
    } on AuthRepositoryException catch (e) {
      setState(() {
        _errorMessageKey = ref
            .read(failureMessageMapperProvider)
            .messageKeyFor(e.failure);
      });
    } finally {
      if (mounted) setState(() => _submitting = _SubmittingAction.none);
    }
  }

  /// Shown once, right after the very first successful "remember me"
  /// sign-in on a biometric-capable device that hasn't already enabled
  /// it — spec: "İlk defa başarılı girişten sonra kullanıcıya biyometrik
  /// girişi etkinleştirmek isteyip istemediğini sor." A declined prompt
  /// just leaves biometrics off; it never blocks or retries itself on a
  /// later sign-in.
  Future<void> _maybeOfferBiometricEnrollment() async {
    if (!_rememberMe) return;
    final authRepository = ref.read(authRepositoryProvider);
    if (await authRepository.isBiometricLoginEnabled()) return;

    final capability = await ref
        .read(biometricAuthenticatorProvider)
        .checkCapability();
    if (capability != BiometricCapability.available) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.authBiometricEnablePromptTitle),
        content: Text(l10n.authBiometricEnablePromptBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.authBiometricEnableDecline),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.authBiometricEnableConfirm),
          ),
        ],
      ),
    );
    if (accepted == true) {
      await authRepository.setBiometricLoginEnabled(true);
    }
  }

  Future<void> _signInWithBiometrics() async {
    setState(() {
      _submitting = _SubmittingAction.biometric;
      _errorMessageKey = null;
    });
    try {
      final l10n = AppLocalizations.of(context);
      final outcome = await ref
          .read(biometricAuthenticatorProvider)
          .authenticate(reason: l10n.authBiometricSignIn);
      // A cancelled or failed OS prompt is not an app error — the user
      // simply stays on this screen with the normal password form still
      // available, per spec: "iptal edilirse veya başarısız olursa normal
      // şifreyle giriş seçeneği açık kalsın."
      if (outcome != BiometricAuthOutcome.success) return;

      await ref.read(authRepositoryProvider).signInWithBiometrics();
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.signInCompleted(method: 'biometric'));
      if (mounted) widget.onSignedIn();
    } on AuthRepositoryException catch (e) {
      setState(() {
        _errorMessageKey = ref
            .read(failureMessageMapperProvider)
            .messageKeyFor(e.failure);
      });
    } finally {
      if (mounted) setState(() => _submitting = _SubmittingAction.none);
    }
  }

  Future<void> _signInWithSocial(
    Future<AuthResult> Function() signIn,
    String method,
    _SubmittingAction action,
  ) async {
    setState(() {
      _submitting = action;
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
      if (mounted) setState(() => _submitting = _SubmittingAction.none);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authRepository = ref.read(authRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(tileSize: 20),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                l10n.welcomeSignIn,
                style: const TextStyle(fontWeight: FontWeight.w800),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      extendBodyBehindAppBar: false,
      body: Stack(
        children: [
          const Positioned.fill(child: GameBackground()),
          SafeArea(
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
                      enabled: !_isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.authPasswordLabel,
                      controller: _passwordController,
                      obscureText: true,
                      enabled: !_isSubmitting,
                      showLabel: l10n.commonShowPassword,
                      hideLabel: l10n.commonHidePassword,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: _isSubmitting
                                ? null
                                : (value) => setState(
                                    () => _rememberMe = value ?? false,
                                  ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l10n.authRememberMe,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        TextActionButton(
                          label: l10n.authForgotPassword,
                          onPressed: _isSubmitting
                              ? null
                              : () => context.push('/forgot-password'),
                        ),
                      ],
                    ),
                    if (_biometricAvailability ==
                        _BiometricAvailability.available) ...[
                      const SizedBox(height: AppSpacing.sm),
                      SecondaryGameButton(
                        label: l10n.authBiometricSignIn,
                        icon: Icons.fingerprint,
                        isLoading: _submitting == _SubmittingAction.biometric,
                        onPressed: _isSubmitting ? null : _signInWithBiometrics,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    if (_errorMessageKey != null) ...[
                      ErrorStateView(
                        message: _mapErrorKey(l10n, _errorMessageKey!),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    PrimaryGameButton(
                      label: l10n.authSignInSubmit,
                      isLoading: _submitting == _SubmittingAction.password,
                      onPressed: _isSubmitting ? null : _submit,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _Divider(),
                    const SizedBox(height: AppSpacing.lg),
                    SocialSignInButton(
                      label: l10n.authSignInWithGoogle,
                      leading: GoogleLogo(
                        semanticLabel: l10n.authGoogleLogoSemanticLabel,
                      ),
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.textPrimary,
                      borderColor: AppColors.border,
                      isLoading: _submitting == _SubmittingAction.google,
                      onPressed: _isSubmitting
                          ? null
                          : () => _signInWithSocial(
                              authRepository.signInWithGoogle,
                              'google',
                              _SubmittingAction.google,
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SocialSignInButton(
                      label: l10n.authSignInWithApple,
                      leading: Icon(
                        Icons.apple,
                        color: Colors.white,
                        size: 22,
                        semanticLabel: l10n.authAppleLogoSemanticLabel,
                      ),
                      backgroundColor: AppColors.ink,
                      foregroundColor: Colors.white,
                      isLoading: _submitting == _SubmittingAction.apple,
                      onPressed: _isSubmitting
                          ? null
                          : () => _signInWithSocial(
                              authRepository.signInWithApple,
                              'apple',
                              _SubmittingAction.apple,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
    'error.configuration' => l10n.errorConfiguration,
    _ => l10n.errorUnknown,
  };
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Row(
    children: [Expanded(child: Divider(color: AppColors.border))],
  );
}
