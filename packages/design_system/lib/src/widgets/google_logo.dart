import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The official multi-color Google "G" mark, bundled as a real vector
/// asset (`assets/branding/google_logo.svg`) rather than an emoji or text
/// glyph stand-in — see [SocialSignInButton].
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({this.size = 20, this.semanticLabel, super.key});

  final double size;

  /// Passed in already localized (this package has no localization
  /// dependency) — e.g. "Google logo". `null` excludes it from the
  /// semantics tree entirely, leaving the enclosing button's own label
  /// (set by [SocialSignInButton.label]) as the single accessible name a
  /// screen reader announces, so the icon isn't read out twice.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture.asset(
      'packages/design_system/assets/branding/google_logo.svg',
      width: size,
      height: size,
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: svg)
        : Semantics(label: semanticLabel, image: true, child: svg);
  }
}
