import 'package:flutter/material.dart';

import '../branding/brand_config.dart';
import '../tokens/app_colors.dart';

/// The "3 2 1!" brand lockup: a row of tile chips read from
/// [BrandConfig.tiles], with the final tile rendered as a solid,
/// high-emphasis chip. Purely presentational — swap [BrandConfig] once the
/// real logo/branding is confirmed, not this widget.
class BrandLogo extends StatelessWidget {
  const BrandLogo({this.tileSize = 38, super.key});

  final double tileSize;

  @override
  Widget build(BuildContext context) {
    final tiles = BrandConfig.tiles;
    return Semantics(
      label: tiles.join(),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i != 0) SizedBox(width: tileSize * 0.14),
            _BrandTile(
              label: tiles[i],
              size: tileSize,
              isLast: i == tiles.length - 1,
            ),
          ],
        ],
      ),
    );
  }
}

class _BrandTile extends StatelessWidget {
  const _BrandTile({
    required this.label,
    required this.size,
    required this.isLast,
  });

  final String label;
  final double size;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 1.16,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isLast ? AppColors.primaryGreenDark : AppColors.surface,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: isLast ? null : Border.all(color: AppColors.ink, width: 1.5),
        boxShadow: isLast
            ? [
                BoxShadow(
                  color: AppColors.primaryGreenDark.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w900,
          height: 1,
          letterSpacing: -0.5,
          color: isLast ? AppColors.surface : AppColors.ink,
        ),
      ),
    );
  }
}
