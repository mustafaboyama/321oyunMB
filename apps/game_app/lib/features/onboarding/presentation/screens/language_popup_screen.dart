import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/locale_providers.dart';

/// spec §8: shown once on first launch, pre-selecting the detected
/// device language, letting the user confirm or change it.
class LanguagePopupScreen extends ConsumerStatefulWidget {
  const LanguagePopupScreen({super.key});

  @override
  ConsumerState<LanguagePopupScreen> createState() =>
      _LanguagePopupScreenState();
}

class _LanguagePopupScreenState extends ConsumerState<LanguagePopupScreen> {
  String? _selectedTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeAsync = ref.watch(localeControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 480,
          child: localeAsync.when(
            loading: () => const LoadingStateView(),
            error: (error, stackTrace) =>
                ErrorStateView(message: l10n.errorUnknown),
            data: (detected) {
              final selected = _selectedTag ?? detected.value;
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      l10n.languagePopupTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.languagePopupSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: RadioGroup<String>(
                        groupValue: selected,
                        onChanged: (value) =>
                            setState(() => _selectedTag = value),
                        child: ListView.builder(
                          itemCount: SupportedLocales.all.length,
                          itemBuilder: (context, index) {
                            final locale = SupportedLocales.all[index];
                            final isSelected = locale.tag.value == selected;
                            return RadioListTile<String>(
                              value: locale.tag.value,
                              enabled: locale.isFullyTranslated,
                              selected: isSelected,
                              title: Text(locale.nativeName),
                              secondary: locale.isFullyTranslated
                                  ? null
                                  : AppBadge(
                                      label: l10n.commonComingSoon,
                                      tone: AppBadgeTone.neutral,
                                    ),
                            );
                          },
                        ),
                      ),
                    ),
                    PrimaryButton(
                      label: l10n.languagePopupConfirm,
                      onPressed: () async {
                        // Navigate explicitly rather than relying solely on
                        // the router's refreshListenable: if the confirmed
                        // locale equals the already-detected one (the
                        // common case — the user just accepts the
                        // detected language), the provider's AsyncValue
                        // doesn't change, ref.listen never fires, and the
                        // app would otherwise be stuck here forever
                        // (caught via a real browser run).
                        await ref
                            .read(localeControllerProvider.notifier)
                            .selectLocale(
                              SupportedLocales.findByTag(selected)!.tag,
                            );
                        if (context.mounted) context.go('/welcome');
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
