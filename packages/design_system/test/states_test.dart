import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoadingStateView', () {
    testWidgets('shows a spinner and an optional message', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: LoadingStateView(message: 'Loading profile…')),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading profile…'), findsOneWidget);
    });

    testWidgets('renders without a message', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoadingStateView()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('EmptyStateView', () {
    testWidgets('shows title, message, and an optional action', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: EmptyStateView(
            title: 'No results',
            message: 'Try a different search.',
            actionLabel: 'Retry',
            onAction: () => tapped = true,
          ),
        ),
      );

      expect(find.text('No results'), findsOneWidget);
      expect(find.text('Try a different search.'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      expect(tapped, isTrue);
    });
  });

  group('ErrorStateView', () {
    testWidgets('shows the message and an optional retry button', (
      tester,
    ) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: ErrorStateView(
            message: 'Something went wrong.',
            retryLabel: 'Try again',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Something went wrong.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retried, isTrue);
    });

    testWidgets('renders without a retry action', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ErrorStateView(message: 'Something went wrong.'),
        ),
      );
      expect(find.text('Something went wrong.'), findsOneWidget);
    });
  });

  group('ComingSoonPlaceholder', () {
    testWidgets('shows title, preview badge, and description', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ComingSoonPlaceholder(
            title: 'Clans',
            previewLabel: 'Preview',
            description: 'Not built yet.',
          ),
        ),
      );

      expect(find.text('Clans'), findsOneWidget);
      expect(find.text('Preview'), findsOneWidget);
      expect(find.text('Not built yet.'), findsOneWidget);
    });
  });
}
