import 'package:flutter/material.dart';

/// Shared loading state for any async screen (spec: "every asynchronous
/// screen must support loading, success, empty and error states").
class LoadingStateView extends StatelessWidget {
  const LoadingStateView({this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(message!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
