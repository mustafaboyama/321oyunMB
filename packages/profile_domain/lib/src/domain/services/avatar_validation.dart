import '../entities/avatar_source.dart';

/// Only JPEG/PNG — matches what `image_picker` actually hands back on
/// every platform this app targets.
const Set<String> allowedAvatarMimeTypes = {'image/jpeg', 'image/png'};

/// This mock repository stores an uploaded photo as a size-capped inline
/// `data:` URL through the same `KeyValueStore` every other mocked
/// resource in this app uses — not real object storage. 500 KB keeps
/// that comfortably under `shared_preferences`' practical per-value size
/// budget; a real backend would raise this considerably once photos go
/// to actual object storage instead (see `docs/profile.md`).
const int maxAvatarBytes = 500 * 1024;

enum AvatarValidationError { unsupportedType, tooLarge }

/// Thrown by [ProfileRepository.updateAvatar] — client-side validation in
/// the picker UI is only ever a courtesy; this is the enforcement point
/// that actually matters (spec: never trust the client alone).
final class InvalidAvatarException implements Exception {
  const InvalidAvatarException(this.error);

  final AvatarValidationError error;

  @override
  String toString() => 'InvalidAvatarException($error)';
}

/// `null` means valid. Pure, so the picker UI (instant feedback before
/// even attempting to save) and [ProfileRepository.updateAvatar] (the
/// real enforcement point) can share the exact same rule instead of two
/// copies that could drift apart. [PresetAvatarSource] is always valid —
/// these constraints only apply to an uploaded photo.
AvatarValidationError? validateAvatarSource(AvatarSource source) {
  if (source is! UploadedPhotoAvatarSource) return null;
  if (!allowedAvatarMimeTypes.contains(source.mimeType)) {
    return AvatarValidationError.unsupportedType;
  }
  if (source.bytes.length > maxAvatarBytes) {
    return AvatarValidationError.tooLarge;
  }
  return null;
}

/// A collision-resistant, sanitized object key — what a real backend
/// would use as the uploaded file's storage path. This mock repository
/// doesn't write to a real filesystem/object store (see [maxAvatarBytes]'s
/// doc comment), but still computes this exactly as a real upload
/// pipeline would need to, rather than skipping the step entirely.
String safeAvatarFilename({required String userId, required String mimeType}) {
  final sanitizedUserId = userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  final extension = switch (mimeType) {
    'image/png' => 'png',
    _ => 'jpg',
  };
  return '$sanitizedUserId-${DateTime.now().microsecondsSinceEpoch}.$extension';
}
