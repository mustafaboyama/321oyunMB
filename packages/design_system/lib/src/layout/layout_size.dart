import 'package:flutter/widgets.dart';

/// Breakpoints drive which navigation chrome an app shell renders (bottom
/// nav / rail / sidebar) — see `docs/architecture.md` §7. Business logic
/// and providers never branch on [LayoutSize]; only chrome does.
enum LayoutSize { mobile, tablet, desktop }

LayoutSize layoutSizeOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 1024) return LayoutSize.desktop;
  if (width >= 640) return LayoutSize.tablet;
  return LayoutSize.mobile;
}
