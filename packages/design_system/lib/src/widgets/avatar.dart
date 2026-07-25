import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import 'avatar_presets.dart';

/// A user's avatar — an uploaded photo, one of the app's own
/// [avatarPresets], or (the default, and the fallback for a corrupted/
/// unrecognized [avatarUrl]) generated initials over a deterministic
/// color picked from [AppColors.avatarPalette] by [seed]. [avatarUrl]
/// matches exactly what `Profile.avatarUrl`/`ProfileRepository.
/// updateAvatar` produce: `null`, `'preset:` plus a preset id, or a
/// `data:` URL — see `docs/profile.md` for why an uploaded photo is
/// stored that way rather than fetched from real object storage.
class Avatar extends StatelessWidget {
  const Avatar({
    required this.displayName,
    required this.seed,
    this.avatarUrl,
    this.size = 40,
    super.key,
  });

  final String displayName;
  final String seed;
  final String? avatarUrl;
  final double size;

  String get _initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Color get _color {
    final hash = seed.codeUnits.fold<int>(0, (acc, code) => acc + code);
    return AppColors.avatarPalette[hash % AppColors.avatarPalette.length];
  }

  Widget _initialsAvatar() => CircleAvatar(
    radius: size / 2,
    backgroundColor: _color,
    child: Text(
      _initials,
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: size * 0.4,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    Widget content;
    if (url != null && url.startsWith('preset:')) {
      final preset = avatarPresetById(url.substring('preset:'.length));
      content = preset == null
          ? _initialsAvatar()
          : CircleAvatar(
              radius: size / 2,
              backgroundColor: preset.color,
              child: Icon(preset.icon, color: Colors.white, size: size * 0.55),
            );
    } else if (url != null && url.startsWith('data:')) {
      final bytes = _decodeDataUrl(url);
      content = bytes == null
          ? _initialsAvatar()
          : ClipOval(
              child: Image.memory(
                bytes,
                width: size,
                height: size,
                fit: BoxFit.cover,
                // A corrupted/undecodable image never crashes the
                // screen — falls back to the initials avatar (spec:
                // "hatalı görsel fallback'i").
                errorBuilder: (context, error, stackTrace) => _initialsAvatar(),
              ),
            );
    } else {
      content = _initialsAvatar();
    }

    return Semantics(label: displayName, child: content);
  }

  Uint8List? _decodeDataUrl(String url) {
    final commaIndex = url.indexOf(',');
    if (commaIndex == -1) return null;
    try {
      return base64Decode(url.substring(commaIndex + 1));
    } on FormatException {
      return null;
    }
  }
}
