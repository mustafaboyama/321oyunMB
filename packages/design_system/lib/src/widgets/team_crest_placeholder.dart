import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Generated placeholder crest: team initials over a deterministic color
/// derived from [teamId]. No real club logos/crests are bundled — see
/// `docs/football-data.md`.
class TeamCrestPlaceholder extends StatelessWidget {
  const TeamCrestPlaceholder({
    required this.teamName,
    required this.teamId,
    this.size = 32,
    super.key,
  });

  final String teamName;
  final String teamId;
  final double size;

  String get _initials {
    final parts = teamName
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
    final hash = teamId.codeUnits.fold<int>(0, (acc, code) => acc + code);
    return AppColors.avatarPalette[hash % AppColors.avatarPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: teamName,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: _color,
          borderRadius: BorderRadius.circular(size * 0.25),
        ),
        alignment: Alignment.center,
        child: Text(
          _initials,
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.38,
          ),
        ),
      ),
    );
  }
}
