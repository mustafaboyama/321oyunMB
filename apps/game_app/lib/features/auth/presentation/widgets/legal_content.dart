import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

/// Which legal document a modal/link refers to.
enum LegalContentType { termsOfService, privacyPolicy }

/// Source of legal document title/body text, kept separate from the
/// registration form so the placeholder copy can be swapped for real
/// content (or wired to a CMS/remote source) in one place later.
class LegalContentService {
  const LegalContentService();

  String titleFor(AppLocalizations l10n, LegalContentType type) =>
      switch (type) {
        LegalContentType.termsOfService => l10n.registerTermsLinkText,
        LegalContentType.privacyPolicy => l10n.registerPrivacyLinkText,
      };

  /// Placeholder body for both documents today (spec: "Bu alan daha sonra
  /// güncellenecektir."). Kept as a per-type lookup (rather than a single
  /// shared string) so real, distinct content can replace each
  /// independently without changing this method's shape.
  String bodyFor(AppLocalizations l10n, LegalContentType type) =>
      switch (type) {
        LegalContentType.termsOfService => l10n.legalPlaceholderBody,
        LegalContentType.privacyPolicy => l10n.legalPlaceholderBody,
      };
}

/// Opens [type]'s content in a bottom sheet. Reading it does not accept
/// it — the caller's consent checkbox is a separate, explicit action —
/// and closing this sheet returns the user to the form with whatever
/// they'd already typed still intact (the form itself is never
/// unmounted; this is just an overlay).
Future<void> showLegalContentModal(
  BuildContext context,
  LegalContentType type,
) {
  final l10n = AppLocalizations.of(context);
  const service = LegalContentService();
  return showAppBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              service.titleFor(l10n, type),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              child: SingleChildScrollView(
                child: Text(
                  service.bodyFor(l10n, type),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.commonDone,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One mandatory-consent row: a checkbox plus a wrapping sentence whose
/// middle segment ([linkText]) is a tappable link opening the full
/// document (spec: "Kullanım Koşulları'nı kabul ediyorum" cümlesindeki
/// bölüm bağlantı gibi görünsün ve tıklanabilsin"). Deliberately compact
/// (small text, tight padding) per spec §6 — shrink the consent section —
/// while keeping the checkbox's own tap target at the accessible minimum.
class ConsentLine extends StatelessWidget {
  const ConsentLine({
    required this.value,
    required this.onChanged,
    required this.prefix,
    required this.linkText,
    required this.suffix,
    required this.onLinkTap,
    this.errorText,
    super.key,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;
  final String prefix;
  final String linkText;
  final String suffix;
  final VoidCallback onLinkTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final bodyStyle =
        Theme.of(context).textTheme.bodySmall ??
        const TextStyle(fontSize: 12, color: AppColors.textPrimary);
    final linkStyle = bodyStyle.copyWith(
      color: AppColors.primaryGreenDark,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.primaryGreenDark,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Checkbox(value: value, onChanged: onChanged),
            ),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (prefix.isNotEmpty) Text(prefix, style: bodyStyle),
                  InkWell(
                    onTap: onLinkTap,
                    child: Text(linkText, style: linkStyle),
                  ),
                  if (suffix.isNotEmpty) Text(suffix, style: bodyStyle),
                ],
              ),
            ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 44, top: 2),
            child: Text(
              errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );
  }
}
