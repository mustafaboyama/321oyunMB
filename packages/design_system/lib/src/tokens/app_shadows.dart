import 'package:flutter/widgets.dart';

final class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> low = [
    BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> medium = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 12, offset: Offset(0, 4)),
  ];
}
