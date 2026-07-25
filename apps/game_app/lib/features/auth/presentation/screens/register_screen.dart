import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:shared_models/shared_models.dart';

import '../../../../app/providers/core_providers.dart';
import '../controllers/registration_validators.dart';
import '../widgets/country_catalog.dart';
import '../widgets/country_selector.dart';
import '../widgets/legal_content.dart';

enum _UsernameAvailability { idle, checking, available, taken }

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({required this.onRegistered, super.key});

  final VoidCallback onRegistered;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();

  String _countryCode = countryCatalog.first.code;
  bool _acceptedTerms = false;
  bool _acknowledgedPrivacy = false;
  MarketingConsent? _marketingConsent;

  RegistrationFieldErrors _errors = const RegistrationFieldErrors();
  bool _isSubmitting = false;
  String? _submitError;

  Timer? _usernameDebounce;
  int _usernameCheckToken = 0;
  _UsernameAvailability _usernameAvailability = _UsernameAvailability.idle;

  @override
  void initState() {
    super.initState();
    _countryCode = detectDefaultCountryCode(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
  }

  @override
  void dispose() {
    _usernameDebounce?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _usernameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    _usernameDebounce?.cancel();
    setState(() {
      _usernameAvailability = _UsernameAvailability.idle;
      if (_errors.username != null) {
        _errors = _errors.copyWith(username: () => null);
      }
    });

    final formatError = ref.read(usernameValidatorProvider).validate(value);
    if (formatError != null || value.trim().isEmpty) return;

    _usernameDebounce = Timer(
      const Duration(milliseconds: 500),
      () => _checkUsernameAvailability(value),
    );
  }

  Future<void> _checkUsernameAvailability(String value) async {
    final token = ++_usernameCheckToken;
    setState(() => _usernameAvailability = _UsernameAvailability.checking);
    final available = await ref
        .read(authRepositoryProvider)
        .isUsernameAvailable(value);
    if (!mounted || token != _usernameCheckToken) return;
    setState(() {
      _usernameAvailability = available
          ? _UsernameAvailability.available
          : _UsernameAvailability.taken;
    });
  }

  Future<void> _submit(AppLocalizations l10n) async {
    ref
        .read(analyticsServiceProvider)
        .track(AnalyticsEvent.registrationStarted());

    final errors = validateRegistrationForm(
      email: _emailController.text,
      password: _passwordController.text,
      passwordConfirmation: _passwordConfirmController.text,
      username: _usernameController.text,
      displayName: _displayNameController.text,
      acceptedTermsOfService: _acceptedTerms,
      acknowledgedPrivacyPolicy: _acknowledgedPrivacy,
      usernameValidator: ref.read(usernameValidatorProvider),
    );
    setState(() {
      _errors = errors;
      _submitError = null;
    });
    if (!errors.isValid) return;

    setState(() => _isSubmitting = true);
    try {
      final profile = RegistrationProfile(
        email: _emailController.text.trim().toLowerCase(),
        password: _passwordController.text,
        passwordConfirmation: _passwordConfirmController.text,
        username: _usernameController.text.trim(),
        displayName: _displayNameController.text.trim(),
        countryCode: CountryCode(_countryCode),
        acceptedTermsOfService: _acceptedTerms,
        acknowledgedPrivacyPolicy: _acknowledgedPrivacy,
        // Optional (spec: "Pazarlama izni zorunlu olmamalı") — an unset
        // choice is recorded as `deny`, never silently upgraded to
        // `allow`.
        marketingConsent: _marketingConsent ?? MarketingConsent.deny,
        acceptedAt: DateTime.now(),
      );
      await ref
          .read(authRepositoryProvider)
          .registerWithEmail(
            email: profile.email,
            password: profile.password,
            profile: profile,
          );
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.registrationCompleted(method: 'email'));
      if (mounted) widget.onRegistered();
    } on AuthRepositoryException catch (e) {
      _handleRegistrationFailure(e.failure);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// A username/email conflict is shown inline on the owning field — the
  /// same place format errors already appear — rather than only as a
  /// generic banner, per spec: "doluysa anlaşılır bir hata durumu göster."
  /// This can happen even after the live availability check said
  /// "available": a race with another registration between that check and
  /// this submit. The server-side check inside `registerWithEmail` is the
  /// authoritative one either way.
  void _handleRegistrationFailure(Failure failure) {
    if (failure is ConflictFailure && failure.field == 'username') {
      // Shown via the availability hint below the field (the same place
      // the live debounced check reports "taken"), not the field's own
      // errorText — one message source instead of two disagreeing ones.
      setState(() => _usernameAvailability = _UsernameAvailability.taken);
      return;
    }
    if (failure is ConflictFailure && failure.field == 'email') {
      setState(() => _errors = _errors.copyWith(email: () => 'taken'));
      return;
    }
    setState(() {
      _submitError = ref
          .read(failureMessageMapperProvider)
          .messageKeyFor(failure);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(tileSize: 20),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                l10n.registerTitle,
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
              maxWidth: 480,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: l10n.registerEmailLabel,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      errorText: _errorText(l10n, 'email', _errors.email),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.registerDisplayNameLabel,
                      controller: _displayNameController,
                      errorText: _errorText(
                        l10n,
                        'displayName',
                        _errors.displayName,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.registerUsernameLabel,
                      controller: _usernameController,
                      autofillHints: const [AutofillHints.newUsername],
                      errorText: _errorText(l10n, 'username', _errors.username),
                      onChanged: _onUsernameChanged,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 4),
                      child: _UsernameAvailabilityHint(
                        l10n: l10n,
                        state: _usernameAvailability,
                        helperText: l10n.registerUsernameHelper,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.registerPasswordLabel,
                      controller: _passwordController,
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      errorText: _errorText(l10n, 'password', _errors.password),
                      showLabel: l10n.commonShowPassword,
                      hideLabel: l10n.commonHidePassword,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.registerPasswordConfirmLabel,
                      controller: _passwordConfirmController,
                      obscureText: true,
                      errorText: _errorText(
                        l10n,
                        'passwordConfirmation',
                        _errors.passwordConfirmation,
                      ),
                      showLabel: l10n.commonShowPassword,
                      hideLabel: l10n.commonHidePassword,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CountrySelector(
                      selectedCode: _countryCode,
                      onChanged: (value) =>
                          setState(() => _countryCode = value),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Mandatory consent (spec §6-7): compact, but the
                    // linked document text stays a real tap target and
                    // the checkbox stays at the accessible minimum size.
                    ConsentLine(
                      value: _acceptedTerms,
                      onChanged: (value) =>
                          setState(() => _acceptedTerms = value ?? false),
                      prefix: l10n.registerTermsPrefix,
                      linkText: l10n.registerTermsLinkText,
                      suffix: l10n.registerTermsSuffix,
                      onLinkTap: () => showLegalContentModal(
                        context,
                        LegalContentType.termsOfService,
                      ),
                      errorText: _errors.terms != null
                          ? l10n.validationTermsRequired
                          : null,
                    ),
                    ConsentLine(
                      value: _acknowledgedPrivacy,
                      onChanged: (value) =>
                          setState(() => _acknowledgedPrivacy = value ?? false),
                      prefix: l10n.registerPrivacyPrefix,
                      linkText: l10n.registerPrivacyLinkText,
                      suffix: l10n.registerPrivacySuffix,
                      onLinkTap: () => showLegalContentModal(
                        context,
                        LegalContentType.privacyPolicy,
                      ),
                      errorText: _errors.privacy != null
                          ? l10n.validationPrivacyRequired
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.registerMarketingTitle,
                            style: Theme.of(context).textTheme.labelSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        AppBadge(
                          label: l10n.registerMarketingOptionalLabel,
                          tone: AppBadgeTone.neutral,
                        ),
                      ],
                    ),
                    RadioGroup<MarketingConsent>(
                      groupValue: _marketingConsent,
                      onChanged: (value) =>
                          setState(() => _marketingConsent = value),
                      child: Column(
                        children: [
                          RadioListTile<MarketingConsent>(
                            value: MarketingConsent.allow,
                            title: Text(
                              l10n.registerMarketingAllow,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            contentPadding: EdgeInsets.zero,
                          ),
                          RadioListTile<MarketingConsent>(
                            value: MarketingConsent.deny,
                            title: Text(
                              l10n.registerMarketingDeny,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (_submitError != null) ...[
                      ErrorStateView(
                        message: _mapErrorKey(l10n, _submitError!),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    PrimaryGameButton(
                      label: l10n.registerSubmit,
                      isLoading: _isSubmitting,
                      onPressed: () => _submit(l10n),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _errorText(AppLocalizations l10n, String field, String? key) {
    if (key == null) return null;
    return switch (field) {
      'email' =>
        key == 'taken'
            ? l10n.validationEmailTaken
            : l10n.validationEmailInvalid,
      'password' => l10n.validationPasswordTooShort,
      'passwordConfirmation' => l10n.validationPasswordsDontMatch,
      'displayName' => l10n.validationDisplayNameRequired,
      'username' => switch (key) {
        'invalidLength' => l10n.validationUsernameLength,
        'invalidCharacters' => l10n.validationUsernameCharacters,
        'edgePeriod' => l10n.validationUsernameEdgePeriod,
        'consecutivePeriods' => l10n.validationUsernameConsecutivePeriods,
        'reserved' => l10n.validationUsernameReserved,
        _ => l10n.validationRequired,
      },
      _ => l10n.validationRequired,
    };
  }

  String _mapErrorKey(AppLocalizations l10n, String key) => switch (key) {
    'error.network' => l10n.errorNetwork,
    'error.offline' => l10n.errorOffline,
    'error.auth' => l10n.errorAuth,
    'error.validation' => l10n.errorValidation,
    'error.authorization' => l10n.errorAuthorization,
    'error.notFound' => l10n.errorNotFound,
    'error.conflict' => l10n.errorConflict,
    'error.usernameTaken' => l10n.validationUsernameTaken,
    'error.emailTaken' => l10n.validationEmailTaken,
    'error.rateLimit' => l10n.errorRateLimit,
    'error.server' => l10n.errorServer,
    _ => l10n.errorUnknown,
  };
}

class _UsernameAvailabilityHint extends StatelessWidget {
  const _UsernameAvailabilityHint({
    required this.l10n,
    required this.state,
    required this.helperText,
  });

  final AppLocalizations l10n;
  final _UsernameAvailability state;
  final String helperText;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;
    return switch (state) {
      _UsernameAvailability.idle => Text(helperText, style: style),
      _UsernameAvailability.checking => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 1.6),
          ),
          const SizedBox(width: 6),
          Text(l10n.registerUsernameChecking, style: style),
        ],
      ),
      _UsernameAvailability.available => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 14, color: AppColors.success),
          const SizedBox(width: 4),
          Text(
            l10n.registerUsernameAvailable,
            style: style?.copyWith(color: AppColors.success),
          ),
        ],
      ),
      _UsernameAvailability.taken => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 14, color: AppColors.error),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              l10n.validationUsernameTaken,
              style: style?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    };
  }
}
