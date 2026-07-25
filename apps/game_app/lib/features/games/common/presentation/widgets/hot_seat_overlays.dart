import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

import '../../hot_seat_session.dart';

/// Full-screen opaque overlay shell shared by the 3 hot-seat moments
/// (hand-off, round reveal, match complete) — same dark-scrim/centered-card
/// visual treatment as `StartCountdownOverlay`, so hot-seat mode reads as
/// part of the same "between-turns" visual language rather than a
/// bolted-on new one.
class _HotSeatOverlayShell extends StatelessWidget {
  const _HotSeatOverlayShell({
    required this.icon,
    required this.title,
    required this.body,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: AppColors.ink.withValues(alpha: 0.94),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 48, color: AppColors.primaryGreen),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: AppColors.surface),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    body,
                    const SizedBox(height: AppSpacing.lg),
                    ...actions,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _lightBody(BuildContext context, String text) => Text(
  text,
  textAlign: TextAlign.center,
  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    color: AppColors.surface.withValues(alpha: 0.85),
  ),
);

/// Slim persistent banner for each game screen's `AppBar.bottom` during
/// hot-seat play — the turn/round context stays visible once gameplay
/// resumes after an overlay, not just during the overlays themselves.
class HotSeatTurnBanner extends StatelessWidget implements PreferredSizeWidget {
  const HotSeatTurnBanner({required this.session, super.key});

  final HotSeatSession session;

  @override
  Size get preferredSize => const Size.fromHeight(32);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = session.phase == HotSeatPhase.playerTwoTurn
        ? l10n.hotSeatPlayerTwoTurn(session.currentRound, session.totalRounds)
        : l10n.hotSeatPlayerOneTurn(session.currentRound, session.totalRounds);
    return Container(
      height: preferredSize.height,
      alignment: Alignment.center,
      color: AppColors.primaryGreenDark,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.surface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Shown after Player 1 answers, before Player 2's turn. Player 1's result
/// is intentionally never rendered here (or anywhere) until
/// [HotSeatRoundRevealOverlay] shows both together.
class HotSeatHandoffOverlay extends StatelessWidget {
  const HotSeatHandoffOverlay({required this.onReady, super.key});

  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _HotSeatOverlayShell(
      icon: Icons.swap_horiz,
      title: l10n.hotSeatHandoffTitle,
      body: _lightBody(context, l10n.hotSeatHandoffBody),
      actions: [
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            label: l10n.hotSeatHandoffReady,
            onPressed: onReady,
          ),
        ),
      ],
    );
  }
}

/// Shown once both players have answered a round — reveals both results
/// together for the first time, the round's winner, and the running score.
class HotSeatRoundRevealOverlay extends StatelessWidget {
  const HotSeatRoundRevealOverlay({
    required this.session,
    required this.onContinue,
    super.key,
  });

  final HotSeatSession session;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = session.lastRoundResults;
    if (results == null) return const SizedBox.shrink();
    final (first, second) = results;
    final winnerLine = first.points == second.points
        ? l10n.hotSeatRoundTie
        : first.points > second.points
        ? l10n.hotSeatRoundWinnerPlayerOne
        : l10n.hotSeatRoundWinnerPlayerTwo;

    return _HotSeatOverlayShell(
      icon: Icons.emoji_events_outlined,
      title: l10n.hotSeatRoundResultTitle(
        session.currentRound,
        session.totalRounds,
      ),
      body: Column(
        children: [
          Text(
            l10n.hotSeatPlayerOneScore(first.points, first.maxPoints),
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.surface),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.hotSeatPlayerTwoScore(second.points, second.maxPoints),
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.surface),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            winnerLine,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primaryGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _lightBody(
            context,
            l10n.hotSeatFinalScore(session.scores[0], session.scores[1]),
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            label: l10n.commonContinue,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}

/// Shown once every round has been played — total score, winner/tie, and
/// the two ways to leave the match.
class HotSeatMatchResultOverlay extends StatelessWidget {
  const HotSeatMatchResultOverlay({
    required this.session,
    required this.onPlayAgain,
    required this.onExit,
    super.key,
  });

  final HotSeatSession session;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (session.winningPlayer) {
      1 => l10n.hotSeatMatchWinnerPlayerOne,
      2 => l10n.hotSeatMatchWinnerPlayerTwo,
      _ => l10n.hotSeatMatchTie,
    };
    return _HotSeatOverlayShell(
      icon: Icons.military_tech_outlined,
      title: title,
      body: _lightBody(
        context,
        l10n.hotSeatFinalScore(session.scores[0], session.scores[1]),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            label: l10n.gamePlayAgain,
            onPressed: onPlayAgain,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: SecondaryButton(
            label: l10n.hotSeatBackToGames,
            onPressed: onExit,
          ),
        ),
      ],
    );
  }
}
