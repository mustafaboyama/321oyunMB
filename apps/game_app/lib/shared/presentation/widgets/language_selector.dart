import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../app/providers/locale_providers.dart';
import '../../../app/widget_keys.dart';

/// Compact "TR"/"EN"-style language switcher: a small globe+code pill
/// that opens the shared language picker sheet ([showLanguagePickerSheet]).
/// Used on the welcome screen (top-right, spec §2) and reusable anywhere
/// else a lightweight language switch is needed.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeAsync = ref.watch(localeControllerProvider);
    final code = (localeAsync.value?.value ?? '')
        .split(RegExp('[-_]'))
        .first
        .toUpperCase();

    return Semantics(
      button: true,
      label: l10n.languageSelectorSemanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: languageSelectorButtonKey,
          borderRadius: BorderRadius.circular(999),
          onTap: () => showLanguagePickerSheet(context, ref),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.language_outlined,
                  size: 16,
                  color: AppColors.ink,
                ),
                const SizedBox(width: 6),
                Text(
                  code.isEmpty ? '··' : code,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared bottom-sheet language picker: lists every `SupportedLocales.all`
/// entry, persists the choice through `localeControllerProvider`, and
/// applies it immediately. Used by both [LanguageSelector] and the
/// Settings screen so the picker only exists in one place.
Future<void> showLanguagePickerSheet(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final selected = ref.read(localeControllerProvider).value;
  return showAppBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: RadioGroup<String>(
        groupValue: selected?.value,
        onChanged: (value) {
          final tag = SupportedLocales.findByTag(value ?? '')?.tag;
          if (tag == null) return;
          ref.read(localeControllerProvider.notifier).selectLocale(tag);
          Navigator.of(context).pop();
        },
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          children: [
            for (final locale in SupportedLocales.all)
              RadioListTile<String>(
                value: locale.tag.value,
                enabled: locale.isFullyTranslated,
                title: Text(locale.nativeName),
                secondary: locale.isFullyTranslated
                    ? null
                    : AppBadge(
                        label: l10n.commonComingSoon,
                        tone: AppBadgeTone.neutral,
                      ),
              ),
          ],
        ),
      ),
    ),
  );
}
