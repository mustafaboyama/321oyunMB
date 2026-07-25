import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<LayoutSize> pumpAtWidth(WidgetTester tester, double width) async {
    late LayoutSize captured;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              captured = layoutSizeOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return captured;
  }

  testWidgets('resolves mobile below 640', (tester) async {
    expect(await pumpAtWidth(tester, 400), LayoutSize.mobile);
  });

  testWidgets('resolves tablet between 640 and 1024', (tester) async {
    expect(await pumpAtWidth(tester, 800), LayoutSize.tablet);
  });

  testWidgets('resolves desktop at 1024 and above', (tester) async {
    expect(await pumpAtWidth(tester, 1200), LayoutSize.desktop);
  });

  testWidgets('ResponsivePageContainer renders its child at every size', (
    tester,
  ) async {
    for (final width in [400.0, 800.0, 1200.0]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: Size(width, 800)),
          child: const MaterialApp(
            home: ResponsivePageContainer(child: Text('content')),
          ),
        ),
      );
      expect(find.text('content'), findsOneWidget);
    }
  });
}
