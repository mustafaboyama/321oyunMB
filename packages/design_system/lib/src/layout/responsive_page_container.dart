import 'package:flutter/widgets.dart';

import 'layout_size.dart';

/// Caps content width and applies consistent horizontal padding on
/// tablet/desktop so text lines don't stretch edge-to-edge, without any
/// screen needing its own breakpoint logic.
class ResponsivePageContainer extends StatelessWidget {
  const ResponsivePageContainer({
    required this.child,
    this.maxWidth = 960,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final size = layoutSizeOf(context);
    final horizontalPadding = switch (size) {
      LayoutSize.mobile => 16.0,
      LayoutSize.tablet => 24.0,
      LayoutSize.desktop => 32.0,
    };

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: child,
        ),
      ),
    );
  }
}
