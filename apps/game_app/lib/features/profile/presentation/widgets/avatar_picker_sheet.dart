import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localization/localization.dart';
import 'package:profile_domain/profile_domain.dart';
import 'package:shared_models/shared_models.dart';

import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/profile_providers.dart';

/// Lets the user replace their avatar with an uploaded photo or one of
/// the app's own curated presets (spec: never a real, unlicensed club
/// crest/logo). Validation happens twice by design: once here for
/// instant feedback, and again inside `ProfileRepository.updateAvatar`
/// (the real enforcement point — client-side checks are only ever a
/// courtesy).
class AvatarPickerSheet extends ConsumerStatefulWidget {
  const AvatarPickerSheet({required this.userId, super.key});

  final InternalId userId;

  @override
  ConsumerState<AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends ConsumerState<AvatarPickerSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Uint8List? _pickedBytes;
  String? _pickedMimeType;
  String? _selectedPresetId;
  AvatarValidationError? _localError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        // Client-side downscale + quality compression, built into the
        // picker itself — this is what keeps an uploaded avatar well
        // under `maxAvatarBytes` without a separate cropper/compression
        // package (see `avatar_validation.dart`'s doc comment).
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
    } catch (_) {
      setState(() => _localError = AvatarValidationError.unsupportedType);
      return;
    }
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final mimeType = file.mimeType ?? _mimeTypeFromFilename(file.name);
    final source = UploadedPhotoAvatarSource(bytes: bytes, mimeType: mimeType);
    setState(() {
      _pickedBytes = bytes;
      _pickedMimeType = mimeType;
      _selectedPresetId = null;
      _localError = validateAvatarSource(source);
    });
  }

  String _mimeTypeFromFilename(String name) =>
      name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';

  Future<void> _save() async {
    final source = _pickedBytes != null
        ? UploadedPhotoAvatarSource(
            bytes: _pickedBytes!,
            mimeType: _pickedMimeType!,
          )
        : _selectedPresetId != null
        ? PresetAvatarSource(presetId: _selectedPresetId!)
        : null;
    if (source == null) return;

    setState(() {
      _isSaving = true;
      _localError = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateAvatar(userId: widget.userId, source: source);
      ref.invalidate(profileProvider);
      if (mounted) Navigator.of(context).pop();
    } on InvalidAvatarException catch (e) {
      setState(() => _localError = e.error);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSave = _pickedBytes != null || _selectedPresetId != null;
    final hasError = _localError != null;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profileChangeAvatarTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: l10n.profileAvatarTabUpload),
              Tab(text: l10n.profileAvatarTabPresets),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 220,
            child: TabBarView(
              controller: _tabController,
              children: [_uploadTab(l10n), _presetsTab()],
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _localError == AvatarValidationError.tooLarge
                  ? l10n.profileAvatarTooLarge
                  : l10n.profileAvatarInvalidType,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: l10n.profileAvatarSaveButton,
            isLoading: _isSaving,
            onPressed: (canSave && !hasError && !_isSaving) ? _save : null,
          ),
        ],
      ),
    );
  }

  Widget _uploadTab(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_pickedBytes != null)
            ClipOval(
              child: Image.memory(
                _pickedBytes!,
                width: 96,
                height: 96,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                  color: AppColors.disabled,
                ),
              ),
            )
          else
            const Icon(
              Icons.add_a_photo_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(
            label: l10n.profileAvatarChoosePhotoButton,
            onPressed: _pickPhoto,
          ),
        ],
      ),
    );
  }

  Widget _presetsTab() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
      ),
      itemCount: avatarPresets.length,
      itemBuilder: (context, index) {
        final preset = avatarPresets[index];
        final isSelected = _selectedPresetId == preset.id;
        return GestureDetector(
          onTap: () => setState(() {
            _selectedPresetId = preset.id;
            _pickedBytes = null;
            _pickedMimeType = null;
            _localError = null;
          }),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: preset.color,
              border: isSelected
                  ? Border.all(color: AppColors.ink, width: 3)
                  : null,
            ),
            child: Icon(preset.icon, color: Colors.white),
          ),
        );
      },
    );
  }
}
