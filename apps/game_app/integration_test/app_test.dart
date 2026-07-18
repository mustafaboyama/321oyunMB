// Integration test scaffold for the golden path (spec §38):
// Launch → select language → continue as guest → view home → attempt to
// start a game → open the auth gate → register → optional favorite team
// → optional interests → tutorial → authenticated home → profile.
//
// Run with: fvm flutter test integration_test/app_test.dart -d chrome
// (or any connected device/simulator).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/game_app.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/providers/shared_preferences_key_value_store.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app_core/app_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'guest → auth gate → register → onboarding → authenticated home → profile',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesInstanceProvider.overrideWithValue(prefs),
            envConfigProvider.overrideWithValue(
              const EnvConfig(environment: AppEnvironment.development),
            ),
            keyValueStoreProvider.overrideWithValue(
              SharedPreferencesKeyValueStore(prefs),
            ),
          ],
          child: const GameApp(),
        ),
      );

      // Splash → language popup.
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Choose your language'), findsOneWidget);

      // Confirm the detected language.
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Welcome screen.
      expect(find.text('Continue as guest'), findsOneWidget);
      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();

      // Authenticated-free Home, as a guest.
      expect(find.text('Games'), findsWidgets);

      // This scaffold stops here deliberately: the remaining steps
      // (auth gate → register → favorite team → interests → tutorial →
      // authenticated home → profile) require driving a real text-entry
      // registration form end-to-end, which is exercised in isolation by
      // apps/game_app/test/features/auth/register_screen_test.dart. Extending
      // this scaffold to the full chain is tracked in docs/roadmap.md.
    },
  );
}
