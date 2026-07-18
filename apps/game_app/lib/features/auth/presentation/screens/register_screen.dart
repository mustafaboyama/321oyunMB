import 'dart:ui' show PlatformDispatcher;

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

  DateTime? _dateOfBirth;
  String _countryCode = detectDefaultCountryCode(
    PlatformDispatcher.instance.locale,
  );
  bool _acceptedTerms = false;
  bool _acknowledgedPrivacy = false;
  MarketingConsent? _marketingConsent;

  RegistrationFieldErrors _errors = const RegistrationFieldErrors();
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _usernameController.dispose();
    _displayNameController.dispose();
    super.dispose();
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
      dateOfBirth: _dateOfBirth,
      acceptedTermsOfService: _acceptedTerms,
      acknowledgedPrivacyPolicy: _acknowledgedPrivacy,
      marketingConsent: _marketingConsent,
      usernameValidator: ref.read(usernameValidatorProvider),
      agePolicy: const AgePolicy(),
      now: DateTime.now(),
    );
    setState(() {
      _errors = errors;
      _submitError = null;
    });
    if (!errors.isValid) return;

    setState(() => _isSubmitting = true);
    try {
      final profile = RegistrationProfile(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        passwordConfirmation: _passwordConfirmController.text,
        username: _usernameController.text.trim(),
        displayName: _displayNameController.text.trim(),
        dateOfBirth: _dateOfBirth!,
        countryCode: CountryCode(_countryCode),
        acceptedTermsOfService: _acceptedTerms,
        acknowledgedPrivacyPolicy: _acknowledgedPrivacy,
        marketingConsent: _marketingConsent!,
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
      setState(() {
        _submitError = ref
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerTitle)),
      body: SafeArea(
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
                  label: l10n.registerUsernameLabel,
                  controller: _usernameController,
                  autofillHints: const [AutofillHints.newUsername],
                  errorText: _errorText(l10n, 'username', _errors.username),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4),
                  child: Text(
                    l10n.registerUsernameHelper,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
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
                  label: l10n.registerPasswordLabel,
                  controller: _passwordController,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  errorText: _errorText(l10n, 'password', _errors.password),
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
                ),
                const SizedBox(height: AppSpacing.md),
                _DateOfBirthField(
                  label: l10n.registerDateOfBirthLabel,
                  value: _dateOfBirth,
                  errorText: _errorText(
                    l10n,
                    'dateOfBirth',
                    _errors.dateOfBirth,
                  ),
                  onChanged: (value) => setState(() => _dateOfBirth = value),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _countryCode,
                  decoration: InputDecoration(
                    labelText: l10n.registerCountryLabel,
                  ),
                  items: [
                    for (final country in countryCatalog)
                      DropdownMenuItem(
                        value: country.code,
                        child: Text(country.englishName),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _countryCode = value ?? _countryCode),
                ),
                const SizedBox(height: AppSpacing.md),
                CheckboxListTile(
                  value: _acceptedTerms,
                  onChanged: (value) =>
                      setState(() => _acceptedTerms = value ?? false),
                  title: Text(l10n.registerTermsLabel),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                if (_errors.terms != null)
                  Text(
                    l10n.validationTermsRequired,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                CheckboxListTile(
                  value: _acknowledgedPrivacy,
                  onChanged: (value) =>
                      setState(() => _acknowledgedPrivacy = value ?? false),
                  title: Text(l10n.registerPrivacyLabel),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                if (_errors.privacy != null)
                  Text(
                    l10n.validationPrivacyRequired,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.registerMarketingTitle,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                RadioGroup<MarketingConsent>(
                  groupValue: _marketingConsent,
                  onChanged: (value) =>
                      setState(() => _marketingConsent = value),
                  child: Column(
                    children: [
                      RadioListTile<MarketingConsent>(
                        value: MarketingConsent.allow,
                        title: Text(l10n.registerMarketingAllow),
                        contentPadding: EdgeInsets.zero,
                      ),
                      RadioListTile<MarketingConsent>(
                        value: MarketingConsent.deny,
                        title: Text(l10n.registerMarketingDeny),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
                if (_errors.marketing != null)
                  Text(
                    l10n.validationMarketingRequired,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                if (_submitError != null) ...[
                  ErrorStateView(message: _mapErrorKey(l10n, _submitError!)),
                  const SizedBox(height: AppSpacing.md),
                ],
                PrimaryButton(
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
    );
  }

  String? _errorText(AppLocalizations l10n, String field, String? key) {
    if (key == null) return null;
    return switch (field) {
      'email' => l10n.validationEmailInvalid,
      'password' => l10n.validationPasswordTooShort,
      'passwordConfirmation' => l10n.validationPasswordsDontMatch,
      'displayName' => l10n.validationDisplayNameRequired,
      'dateOfBirth' =>
        key == 'invalid'
            ? l10n.validationDateOfBirthInvalid
            : l10n.validationRequired,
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
    'error.rateLimit' => l10n.errorRateLimit,
    'error.server' => l10n.errorServer,
    _ => l10n.errorUnknown,
  };
}

class _DateOfBirthField extends StatelessWidget {
  const _DateOfBirthField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final String? errorText;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime(now.year - 20, now.month, now.day),
          firstDate: DateTime(now.year - 130),
          lastDate: now,
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, errorText: errorText),
        child: Text(
          value == null
              ? ''
              : '${value!.year.toString().padLeft(4, '0')}-${value!.month.toString().padLeft(2, '0')}-${value!.day.toString().padLeft(2, '0')}',
        ),
      ),
    );
  }
}
