// Integration test scaffold for the golden path (spec §38):
// Launch → welcome → continue as guest → view home → attempt to start a
// game → open the auth gate → register → optional favorite team →
// optional interests → tutorial → authenticated home → profile.
//
// Run with: fvm flutter test integration_test/app_test.dart -d chrome
// (or any connected device/simulator).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/game_app.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/providers/shared_preferences_key_value_store.dart';
import 'package:game_app/app/widget_keys.dart';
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

      // Splash → welcome, directly (no standalone language screen). The
      // welcome screen runs a perpetual, slow decorative animation, so
      // `pumpAndSettle` (which waits for zero scheduled frames) would
      // time out by design — pump a bounded number of frames instead.
      // Found by key, not translated text — this test must pass
      // regardless of the device/simulator locale (see `widget_keys.dart`).
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(continueAsGuestButtonKey), findsOneWidget);
      await tester.tap(find.byKey(continueAsGuestButtonKey));
      await tester.pumpAndSettle();

      // Authenticated-free Home, as a guest.
      expect(find.byKey(homeScreenKey), findsOneWidget);

      // This scaffold stops here deliberately: the remaining steps
      // (auth gate → register → favorite team → interests → tutorial →
      // authenticated home → profile) require driving a real text-entry
      // registration form end-to-end, which is exercised in isolation by
      // apps/game_app/test/features/auth/register_screen_test.dart. Extending
      // this scaffold to the full chain is tracked in docs/roadmap.md.
    },
  );
}
