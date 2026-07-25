import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/games/catalogue/game_catalog.dart';
import 'core_providers.dart';

/// Today's Europe/Istanbul calendar day — a plain [Provider], not a
/// ticking clock: it computes once per "epoch" (in the Riverpod sense —
/// until invalidated) rather than re-evaluating on every rebuild.
/// [invalidateDailyGameIfDayChanged] is what actually notices a day
/// change and invalidates this, which cascades to [dailyGameProvider]
/// since it `watch`es this — see that function's doc comment for when
/// it's called (app resume).
final istanbulTodayProvider = Provider<DateTime>(
  (ref) => istanbulDateOnly(DateTime.now()),
);

/// The active game catalogue, already filtered and ordered — see
/// `GameCatalogEntry.dailyRotationOrder`'s doc comment. A `Provider`
/// (not a raw top-level getter call inline in [dailyGameProvider]) so a
/// test can override it with a controlled fake catalogue instead of the
/// app's real one.
final activeGameIdsInOrderProvider = Provider<List<String>>(
  (ref) => activeGamesInDailyRotationOrder.map((g) => g.id).toList(),
);

/// The single source of truth for "what is today's Günün Oyunu" that
/// every widget (the daily-game card, the "Hemen Oyna" button) reads —
/// spec: "İstemcide birbirinden farklı hesaplar yapılmamalı ... Tek bir
/// DailyGameService/repository oluştur." `null` means there is currently
/// no game to feature (empty active catalogue) — a real, renderable
/// state, not an error.
///
/// Riverpod's own `AsyncValue` keeps the last successful data visible
/// while a refresh is in flight (spec: "API'ye ulaşılamıyorsa daha önce
/// başarıyla alınmış bugünün verisi kontrollü olarak kullanılabilir") —
/// there is no real network call to fail against yet (mock-only, no
/// backend), so this is the mechanism already in place for when one
/// exists.
final dailyGameProvider = FutureProvider<DailyGameSelection?>((ref) {
  final today = ref.watch(istanbulTodayProvider);
  final activeIds = ref.watch(activeGameIdsInOrderProvider);
  return ref
      .read(dailyGameRepositoryProvider)
      .getDailyGame(activeGameIdsInOrder: activeIds, date: today);
});

/// Re-checks whether the Europe/Istanbul calendar day has advanced since
/// [istanbulTodayProvider] was last computed, and invalidates it (which
/// cascades to [dailyGameProvider]) if so. Called on app resume (spec:
/// "Kullanıcı uygulamayı gece 00.00'dan sonra açık tutuyorsa günün oyunu
/// uygun lifecycle/focus kontrolüyle yenilensin") — see
/// `DailyGameLifecycleObserver` — rather than on a running timer, since a
/// backgrounded/foregrounded app is the point at which stale "today" data
/// is actually observable to the user.
void invalidateDailyGameIfDayChanged(WidgetRef ref) {
  final cachedToday = ref.read(istanbulTodayProvider);
  final actualToday = istanbulDateOnly(DateTime.now());
  if (actualToday != cachedToday) {
    ref.invalidate(istanbulTodayProvider);
  }
}
