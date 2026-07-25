import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

import 'country_catalog.dart';

/// A searchable country field for the registration form (spec: "Ülke
/// seçimi kalsın ve arama yapılabilen düzgün bir ülke seçici kullan") —
/// replaces the previous plain dropdown, which doesn't scale to
/// [countryCatalog]'s full list on a small screen.
class CountrySelector extends StatelessWidget {
  const CountrySelector({
    required this.selectedCode,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String selectedCode;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = findCountryOption(selectedCode);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final result = await showAppBottomSheet<String>(
          context: context,
          builder: (context) => _CountryPickerSheet(selectedCode: selectedCode),
        );
        if (result != null) onChanged(result);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.registerCountryLabel,
          errorText: errorText,
        ),
        child: Text(selected.englishName),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({required this.selectedCode});

  final String selectedCode;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? countryCatalog
        : countryCatalog
              .where(
                (c) => c.englishName.toLowerCase().contains(normalizedQuery),
              )
              .toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: l10n.registerCountrySearchHint,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: EmptyStateView(title: l10n.errorNotFound),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final country = filtered[index];
                        final isSelected = country.code == widget.selectedCode;
                        return ListTile(
                          title: Text(country.englishName),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: AppColors.primaryGreenDark,
                                )
                              : null,
                          onTap: () => Navigator.of(context).pop(country.code),
                        );
                      },
                    ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
