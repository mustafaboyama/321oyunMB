import 'dart:typed_data';

import 'package:profile_domain/profile_domain.dart';
import 'package:test/test.dart';

void main() {
  group('validateAvatarSource', () {
    test('a preset source is always valid', () {
      expect(
        validateAvatarSource(const PresetAvatarSource(presetId: 'ball_green')),
        isNull,
      );
    });

    test('an allowed mime type under the size cap is valid', () {
      final source = UploadedPhotoAvatarSource(
        bytes: Uint8List(1024),
        mimeType: 'image/jpeg',
      );
      expect(validateAvatarSource(source), isNull);
    });

    test('an unsupported mime type is rejected', () {
      final source = UploadedPhotoAvatarSource(
        bytes: Uint8List(1024),
        mimeType: 'image/gif',
      );
      expect(
        validateAvatarSource(source),
        AvatarValidationError.unsupportedType,
      );
    });

    test('a file over maxAvatarBytes is rejected', () {
      final source = UploadedPhotoAvatarSource(
        bytes: Uint8List(maxAvatarBytes + 1),
        mimeType: 'image/png',
      );
      expect(validateAvatarSource(source), AvatarValidationError.tooLarge);
    });

    test('exactly maxAvatarBytes is still valid (boundary)', () {
      final source = UploadedPhotoAvatarSource(
        bytes: Uint8List(maxAvatarBytes),
        mimeType: 'image/png',
      );
      expect(validateAvatarSource(source), isNull);
    });
  });

  group('safeAvatarFilename', () {
    test('sanitizes non-alphanumeric characters out of the user id', () {
      final filename = safeAvatarFilename(
        userId: 'user@example.com/../etc',
        mimeType: 'image/png',
      );
      expect(filename, isNot(contains('@')));
      expect(filename, isNot(contains('/')));
      expect(filename, isNot(contains('.com')));
      expect(filename, endsWith('.png'));
    });

    test('maps image/jpeg to a .jpg extension', () {
      final filename = safeAvatarFilename(userId: 'u1', mimeType: 'image/jpeg');
      expect(filename, endsWith('.jpg'));
    });
  });
}
