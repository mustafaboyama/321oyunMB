import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';
import 'badge.dart';
import 'cards.dart';

/// Which of the three states a catalogue entry is in — [active] (fully
/// playable today), [comingSoon] (a preview-only/not-yet-built entry,
/// the existing meaning of this app's `isPlayable: false`), or [locked]
/// (reserved for a future real use, e.g. an entry gated behind a level
/// or achievement — not applied to any current catalogue entry, but a
/// real, visually distinct state the card already knows how to render).
enum GameCardStatus { active, locked, comingSoon }

/// A single entry in the game catalogue / home "featured game" sections.
/// [statusLabel] (e.g. "Play now", "Preview", "Locked") must be supplied
/// by the caller already localized. [duration] and [bestScore] are both
/// optional and rendered as small icon+value chips when present — no
/// text label alongside them, since this package stays
/// localization-agnostic (see `StartCountdownOverlay`'s doc comment for
/// the same convention).
class GameCard extends StatefulWidget {
  const GameCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.statusLabel,
    required this.status,
    this.duration,
    this.bestScore,
    this.onTap,
    this.index,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final String statusLabel;
  final GameCardStatus status;

  /// A rough "how long does one round take" hint, e.g. a game's time
  /// limit — shown as a small clock-icon chip. `null` omits the chip
  /// entirely (e.g. an untimed, clue-driven game).
  final Duration? duration;

  /// The player's personal best score for this game, if any has been
  /// recorded yet — shown as a small trophy-icon chip. `null` omits the
  /// chip (no match played yet).
  final int? bestScore;

  final VoidCallback? onTap;

  /// This card's position in its list, 0-based — rendered as a large,
  /// low-opacity watermark numeral (`01`, `02`, ...) behind the content,
  /// matching a common "featured items" card treatment. `null` omits the
  /// watermark entirely (e.g. a single standalone card with no natural
  /// position, like the Home daily-game card).
  final int? index;

  /// The height a fixed-extent grid/list must give a [GameCard] so a
  /// 2-line title, 2-line description, and the meta chip row never
  /// overflow, even with the enlarged text of an accessibility text
  /// scale. Callers that place `GameCard` in a
  /// `SliverGridDelegateWithFixedCrossAxisCount`'s `mainAxisExtent` or a
  /// `SizedBox` height should reference this instead of guessing a pixel
  /// value that can drift out of sync with the card's content.
  static const double preferredHeight = 240;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  AppBadgeTone get _badgeTone => switch (widget.status) {
    GameCardStatus.active => AppBadgeTone.success,
    GameCardStatus.locked => AppBadgeTone.warning,
    GameCardStatus.comingSoon => AppBadgeTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final isLocked = widget.status == GameCardStatus.locked;

    final content = Stack(
      clipBehavior: Clip.none,
      children: [
        if (widget.index != null)
          Positioned(
            top: -10,
            right: -6,
            child: IgnorePointer(
              child: Text(
                (widget.index! + 1).toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  letterSpacing: -3,
                  color: theme.colorScheme.primary.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(
                      alpha: isLocked ? 0.06 : 0.12,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isLocked ? Icons.lock_outline : widget.icon,
                    color: isLocked
                        ? theme.colorScheme.outline
                        : theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                Flexible(
                  child: AppBadge(label: widget.statusLabel, tone: _badgeTone),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.title,
              style: theme.textTheme.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              widget.description,
              style: theme.textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (widget.duration != null || widget.bestScore != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _MetaRow(duration: widget.duration, bestScore: widget.bestScore),
            ],
          ],
        ),
      ],
    );

    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: AppCard(child: content),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({this.duration, this.bestScore});

  final Duration? duration;
  final int? bestScore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (duration != null) ...[
          Icon(
            Icons.timer_outlined,
            size: 13,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(width: 3),
          Text(_formatDuration(duration!), style: theme.textTheme.labelSmall),
        ],
        if (duration != null && bestScore != null)
          const SizedBox(width: AppSpacing.sm),
        if (bestScore != null) ...[
          Icon(
            Icons.emoji_events_outlined,
            size: 13,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(width: 3),
          Text('$bestScore', style: theme.textTheme.labelSmall),
        ],
      ],
    );
  }
}

/// Locale-neutral `M:SS` clock format — no ICU/plural rules needed since
/// this package stays localization-agnostic.
String _formatDuration(Duration d) {
  final minutes = d.inMinutes;
  final seconds = d.inSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
