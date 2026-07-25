import 'dart:convert';

import 'package:shared_models/shared_models.dart';

import '../domain/entities/daily_game_config.dart';
import '../domain/entities/daily_game_selection.dart';
import '../domain/repositories/daily_game_repository.dart';
import '../domain/services/daily_rotation.dart';
import '../domain/services/istanbul_calendar.dart';

const String _istanbulTimezone = 'Europe/Istanbul';

/// DEVELOPMENT-ONLY in-memory-backed [DailyGameRepository]. Manual
/// overrides persist through the injected [KeyValueStore] (so they
/// survive an app restart the same way every other `Mock*` repository's
/// state does — see `docs/architecture.md` §4); the automatic rotation
/// itself is pure computation and needs no storage at all.
final class MockDailyGameRepository implements DailyGameRepository {
  MockDailyGameRepository({
    required KeyValueStore store,
    DailyGameConfig? config,
  }) : _store = store, // ignore: prefer_initializing_formals
       _config = config ?? DailyGameConfig();

  static const _overridesKey = 'daily_game_domain.manual_overrides';

  final KeyValueStore _store;
  final DailyGameConfig _config;

  @override
  Future<DailyGameSelection?> getDailyGame({
    required List<String> activeGameIdsInOrder,
    DateTime? date,
  }) async {
    final resolvedDate = istanbulDateOnly(date ?? DateTime.now());

    final override = await getManualOverride(resolvedDate);
    if (override != null) return override;

    final gameId = resolveAutomaticDailyGameId(
      activeGameIdsInOrder: activeGameIdsInOrder,
      date: resolvedDate,
      epoch: _config.epoch,
    );
    if (gameId == null) return null;

    return DailyGameSelection(
      date: resolvedDate,
      gameId: gameId,
      timezone: _istanbulTimezone,
      source: DailyGameSource.automatic,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<DailyGameSelection> setManualDailyGame({
    required DateTime date,
    required String gameId,
    required String createdBy,
  }) async {
    final resolvedDate = istanbulDateOnly(date);
    final selection = DailyGameSelection(
      date: resolvedDate,
      gameId: gameId,
      timezone: _istanbulTimezone,
      source: DailyGameSource.manual,
      createdBy: createdBy,
      createdAt: DateTime.now(),
    );

    final overrides = await _readOverrides();
    // Keying by date and simply overwriting is what makes "at most one
    // active manual selection per date" true by construction — there is
    // no code path that can produce two.
    overrides[_dateKey(resolvedDate)] = selection;
    await _writeOverrides(overrides);
    return selection;
  }

  @override
  Future<void> clearManualDailyGame(DateTime date) async {
    final overrides = await _readOverrides();
    if (overrides.remove(_dateKey(istanbulDateOnly(date))) != null) {
      await _writeOverrides(overrides);
    }
  }

  @override
  Future<DailyGameSelection?> getManualOverride(DateTime date) async {
    final overrides = await _readOverrides();
    return overrides[_dateKey(istanbulDateOnly(date))];
  }

  String _dateKey(DateTime istanbulDate) =>
      '${istanbulDate.year.toString().padLeft(4, '0')}-'
      '${istanbulDate.month.toString().padLeft(2, '0')}-'
      '${istanbulDate.day.toString().padLeft(2, '0')}';

  Future<Map<String, DailyGameSelection>> _readOverrides() async {
    final raw = await _store.read(_overridesKey);
    if (raw == null || raw.isEmpty) return {};
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return json.map(
      (key, value) =>
          MapEntry(key, _selectionFromJson(value as Map<String, dynamic>)),
    );
  }

  Future<void> _writeOverrides(Map<String, DailyGameSelection> overrides) {
    final json = overrides.map(
      (key, value) => MapEntry(key, _selectionToJson(value)),
    );
    return _store.write(_overridesKey, jsonEncode(json));
  }

  Map<String, dynamic> _selectionToJson(DailyGameSelection selection) => {
    'date': selection.date.toIso8601String(),
    'gameId': selection.gameId,
    'timezone': selection.timezone,
    'source': selection.source.name,
    'createdBy': selection.createdBy,
    'createdAt': selection.createdAt.toIso8601String(),
  };

  DailyGameSelection _selectionFromJson(Map<String, dynamic> json) =>
      DailyGameSelection(
        date: DateTime.parse(json['date'] as String),
        gameId: json['gameId'] as String,
        timezone: json['timezone'] as String,
        source: DailyGameSource.values.byName(json['source'] as String),
        createdBy: json['createdBy'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
