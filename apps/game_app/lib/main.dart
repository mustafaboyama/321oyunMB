import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/game_app.dart';
import 'app/providers/core_providers.dart';
import 'app/providers/shared_preferences_key_value_store.dart';
import 'bootstrap/env.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final envConfig = buildEnvConfig();
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesInstanceProvider.overrideWithValue(sharedPreferences),
        envConfigProvider.overrideWithValue(envConfig),
        keyValueStoreProvider.overrideWithValue(
          SharedPreferencesKeyValueStore(sharedPreferences),
        ),
      ],
      child: const GameApp(),
    ),
  );
}
