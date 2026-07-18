import 'package:equatable/equatable.dart';

enum MatchPhase { waiting, inProgress, completed, abandoned }

final class MatchState extends Equatable {
  const MatchState({
    required this.matchId,
    required this.phase,
    required this.currentQuestionIndex,
    required this.totalQuestions,
  });

  final String matchId;
  final MatchPhase phase;
  final int currentQuestionIndex;
  final int totalQuestions;

  @override
  List<Object?> get props => [
    matchId,
    phase,
    currentQuestionIndex,
    totalQuestions,
  ];
}

/// What a client sends back after a disconnect/reconnect during an online
/// match (spec §27/§28: "reconnection state"). Only meaningful once a real
/// realtime backend exists — the local single-player engine never
/// produces one of these itself.
final class ReconnectionState extends Equatable {
  const ReconnectionState({
    required this.matchId,
    required this.lastKnownPhase,
    required this.lastKnownQuestionIndex,
    required this.reconnectedAt,
  });

  final String matchId;
  final MatchPhase lastKnownPhase;
  final int lastKnownQuestionIndex;
  final DateTime reconnectedAt;

  @override
  List<Object?> get props => [
    matchId,
    lastKnownPhase,
    lastKnownQuestionIndex,
    reconnectedAt,
  ];
}
