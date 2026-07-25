import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournament_domain/tournament_domain.dart';

import 'auth_providers.dart';
import 'core_providers.dart';

/// `null` for a guest/unauthenticated session — mirrors `profileProvider`'s
/// shape. For an authenticated session, also grants today's Europe/Istanbul
/// free-ticket allowance if it hasn't been granted yet (idempotent on the
/// repository side — see `TournamentRepository.grantDailyFreeTickets`), so
/// simply having the wallet chip on screen is what triggers the daily
/// reset, not a running timer.
final ticketSummaryProvider = FutureProvider<TicketSummary?>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return null;

  final userId = session.user.internalId.value;
  final repository = ref.watch(tournamentRepositoryProvider);
  await repository.grantDailyFreeTickets(userId);
  return repository.getTicketSummary(userId);
});
