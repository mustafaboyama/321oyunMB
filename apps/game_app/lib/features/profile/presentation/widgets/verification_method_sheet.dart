import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

/// Opened by tapping the "Unverified" badge — reserves a seam for phone
/// verification (spec: "ileride telefon doğrulamasının eklenebileceği
/// ekran/servis alanı oluştur") without building it or touching the
/// existing email-verification flow (`EmailVerificationCard`) at all.
/// "Verify email" just closes the sheet — the reminder card already
/// below it on this same screen is the real entry point for that flow.
class VerificationMethodSheet extends StatelessWidget {
  const VerificationMethodSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profileVerifyChooseMethodTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.mark_email_unread_outlined,
              color: AppColors.primaryGreenDark,
            ),
            title: Text(l10n.profileVerifyEmailOption),
            onTap: () => Navigator.of(context).pop(),
          ),
          ListTile(
            enabled: false,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.phone_android_outlined),
            title: Text(l10n.profileVerifyPhoneOption),
            trailing: AppBadge(
              label: l10n.commonComingSoon,
              tone: AppBadgeTone.info,
            ),
          ),
        ],
      ),
    );
  }
}
