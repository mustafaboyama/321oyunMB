import 'package:flutter/material.dart';

/// One app-provided avatar option — icon + a fixed color mirroring
/// `AppColors.avatarPalette`. Deliberately Material icons the app
/// already uses elsewhere (soccer ball, trophy, whistle, boot, gloves,
/// medal, flag, star), never a real club crest/logo — the app has no
/// license for those (see `docs/profile.md`).
final class AvatarPreset {
  const AvatarPreset({
    required this.id,
    required this.icon,
    required this.color,
  });

  final String id;
  final IconData icon;
  final Color color;
}

// Dart doesn't allow indexing a const list in a const context, so these
// mirror `AppColors.avatarPalette`'s values as literals rather than
// `AppColors.avatarPalette[n]` — kept in the same order so the two stay
// easy to compare if the palette ever changes.
const List<AvatarPreset> avatarPresets = [
  AvatarPreset(id: 'ball', icon: Icons.sports_soccer, color: Color(0xFF1E8F5F)),
  AvatarPreset(
    id: 'trophy',
    icon: Icons.emoji_events,
    color: Color(0xFF3B82C4),
  ),
  AvatarPreset(
    id: 'whistle',
    icon: Icons.sports_outlined,
    color: Color(0xFFE0A63C),
  ),
  AvatarPreset(
    id: 'boot',
    icon: Icons.directions_walk,
    color: Color(0xFFB65FCF),
  ),
  AvatarPreset(
    id: 'gloves',
    icon: Icons.sports_handball_outlined,
    color: Color(0xFFD64545),
  ),
  AvatarPreset(
    id: 'medal',
    icon: Icons.military_tech,
    color: Color(0xFF14B8A6),
  ),
  AvatarPreset(id: 'flag', icon: Icons.flag, color: Color(0xFF6366F1)),
  AvatarPreset(id: 'star', icon: Icons.star, color: Color(0xFFEA580C)),
];

AvatarPreset? avatarPresetById(String id) {
  for (final preset in avatarPresets) {
    if (preset.id == id) return preset;
  }
  return null;
}
