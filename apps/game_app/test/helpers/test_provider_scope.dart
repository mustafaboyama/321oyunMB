import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:shared_models/shared_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_app/app/providers/core_providers.dart';

/// Common test setup: a [ProviderContainer] with an in-memory
/// `SharedPreferences` instance and a development `EnvConfig`, wired the
/// same way `main.dart` wires them — so widget tests exercise the real
/// provider graph, not a parallel test double of it.
///
/// Returns a container (rather than a raw override list) because
/// Riverpod 3.x's `Override` type is not part of the public API surface
/// — passing overrides straight into `ProviderContainer(overrides: [...])`
/// lets Dart infer the list's type without ever needing to name it.
Future<ProviderContainer> buildTestContainer() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final store = InMemoryKeyValueStore();

  return ProviderContainer(
    overrides: [
      sharedPreferencesInstanceProvider.overrideWithValue(prefs),
      envConfigProvider.overrideWithValue(
        const EnvConfig(environment: AppEnvironment.development),
      ),
      keyValueStoreProvider.overrideWithValue(store),
    ],
  );
}

/// Wraps [child] with the app's localization delegates and the given
/// [container] so widgets under test can read/watch providers exactly as
/// the real app does.
Widget wrapWithTestApp(ProviderContainer container, Widget child) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}
