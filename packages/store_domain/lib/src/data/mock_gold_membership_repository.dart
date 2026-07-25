import 'dart:convert';

import 'package:shared_models/shared_models.dart';

import '../domain/repositories/gold_membership_repository.dart';

final class _Activation {
  const _Activation({required this.requestId, required this.expiresAt});

  final String requestId;
  final DateTime expiresAt;

  Map<String, dynamic> toJson() => {
    'requestId': requestId,
    'expiresAt': expiresAt.toIso8601String(),
  };

  static _Activation fromJson(Map<String, dynamic> json) => _Activation(
    requestId: json['requestId'] as String,
    expiresAt: DateTime.parse(json['expiresAt'] as String),
  );
}

/// DEVELOPMENT-ONLY [GoldMembershipRepository]. `KeyValueStore`-backed,
/// same persistence/idempotency pattern as every other `Mock*`
/// repository in this app.
final class MockGoldMembershipRepository implements GoldMembershipRepository {
  MockGoldMembershipRepository({required KeyValueStore store})
    : _store = store; // ignore: prefer_initializing_formals

  static const _key = 'store_domain.gold_activations';

  final KeyValueStore _store;

  @override
  Future<GoldMembershipState> getStatus(String userId, {DateTime? now}) async {
    final activations = await _readActivations();
    return _resolve(
      userId,
      activations[userId] ?? const [],
      now ?? DateTime.now(),
    );
  }

  @override
  Future<GoldMembershipState> activateGold({
    required String userId,
    required DateTime expiresAt,
    required String requestId,
  }) async {
    final activations = await _readActivations();
    final userActivations = activations[userId] ?? const [];
    final alreadyApplied = userActivations.any((a) => a.requestId == requestId);
    if (!alreadyApplied) {
      activations[userId] = [
        ...userActivations,
        _Activation(requestId: requestId, expiresAt: expiresAt),
      ];
      await _writeActivations(activations);
    }
    return _resolve(userId, activations[userId] ?? const [], DateTime.now());
  }

  GoldMembershipState _resolve(
    String userId,
    List<_Activation> activations,
    DateTime now,
  ) {
    final latest = _latestExpiresAt(activations);
    return GoldMembershipState(
      userId: userId,
      isActive: latest != null && latest.isAfter(now),
      expiresAt: latest,
    );
  }

  DateTime? _latestExpiresAt(List<_Activation> activations) {
    if (activations.isEmpty) return null;
    return activations
        .map((a) => a.expiresAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  Future<Map<String, List<_Activation>>> _readActivations() async {
    final raw = await _store.read(_key);
    if (raw == null || raw.isEmpty) return {};
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return json.map(
      (userId, value) => MapEntry(
        userId,
        (value as List<dynamic>)
            .map((e) => _Activation.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  Future<void> _writeActivations(Map<String, List<_Activation>> activations) {
    final json = activations.map(
      (userId, list) => MapEntry(userId, list.map((a) => a.toJson()).toList()),
    );
    return _store.write(_key, jsonEncode(json));
  }
}
