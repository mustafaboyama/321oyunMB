import 'dart:ui';

import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:shared_models/shared_models.dart';

import 'auth_providers.dart';
import 'core_providers.dart';

/// Resolves and persists the app's active language (spec §8). On first
/// launch, falls back to device-locale detection; once the user picks a
/// language (or the popup auto-confirms a supported detected one), that
/// choice is persisted and — if the user is authenticated — synchronized
/// to their profile through `profile_domain`'s repository abstraction.
final class LocaleController extends AsyncNotifier<LocaleTag> {
  @override
  Future<LocaleTag> build() async {
    final onboardingRepository = ref.watch(onboardingRepositoryProvider);
    final stored = await onboardingRepository.getSelectedLocale();
    if (stored != null) return stored;
    return const LocaleDetector().resolve(PlatformDispatcher.instance.locale);
  }

  Future<void> selectLocale(LocaleTag tag) async {
    final onboardingRepository = ref.read(onboardingRepositoryProvider);
    await onboardingRepository.setSelectedLocale(tag);
    await onboardingRepository.markLanguagePopupSeen();
    state = AsyncData(tag);

    final session = ref.read(authSessionProvider).value;
    if (session is AuthenticatedSession) {
      await ref
          .read(profileRepositoryProvider)
          .updatePreferredLocale(userId: session.user.internalId, locale: tag);
    }
  }
}

final localeControllerProvider =
    AsyncNotifierProvider<LocaleController, LocaleTag>(LocaleController.new);

final hasSeenLanguagePopupProvider = FutureProvider<bool>((ref) {
  return ref.watch(onboardingRepositoryProvider).hasSeenLanguagePopup();
});
