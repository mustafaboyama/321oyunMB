import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// A simple, distinctive text wordmark for the product name — deliberately
/// plain (bold text, tight letter-spacing, brand ink color) rather than the
/// tile-chip `BrandLogo` motif, which is a decorative "3-2-1 countdown"
/// mark, not a literal rendering of the product's name. Takes [text] as a
/// parameter rather than hardcoding it so callers always source it from
/// config/localization (e.g. `AppLocalizations.appName`) — see
/// `docs/unresolved-decisions.md` for why the name itself isn't fixed yet.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({required this.text, this.fontSize = 20, super.key});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.3,
        height: 1,
        color: AppColors.ink,
      ),
    );
  }
}
