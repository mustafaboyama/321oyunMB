import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// What a user picked as their avatar — either their own uploaded photo,
/// or one of the app's own preset icon avatars (spec: never a real,
/// unlicensed club crest/logo — presets are curated by the app itself).
sealed class AvatarSource extends Equatable {
  const AvatarSource();
}

final class UploadedPhotoAvatarSource extends AvatarSource {
  const UploadedPhotoAvatarSource({
    required this.bytes,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String mimeType;

  @override
  List<Object?> get props => [bytes, mimeType];
}

final class PresetAvatarSource extends AvatarSource {
  const PresetAvatarSource({required this.presetId});

  final String presetId;

  @override
  List<Object?> get props => [presetId];
}
