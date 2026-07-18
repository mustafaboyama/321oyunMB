import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Generated placeholder avatar: initials over a deterministic color picked
/// from [AppColors.avatarPalette] by [seed]. No image is fetched or
/// uploaded — see `docs/profile.md` for why avatar upload is deferred to a
/// future `media_domain` package.
class Avatar extends StatelessWidget {
  const Avatar({
    required this.displayName,
    required this.seed,
    this.size = 40,
    super.key,
  });

  final String displayName;
  final String seed;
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

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: displayName,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: _color,
        child: Text(
          _initials,
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }
}
