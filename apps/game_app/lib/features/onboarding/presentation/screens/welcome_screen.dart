import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';
import '../../../../app/widget_keys.dart';
import '../../../../shared/presentation/widgets/language_selector.dart';

/// The app's first screen for a signed-out visitor (spec §1: the old
/// standalone language-selection screen has been removed — language now
/// lives behind [LanguageSelector], top-right, and is applied instantly).
/// A visitor with a valid stored session never renders this screen at all
/// — see the router's redirect state machine.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({
    required this.onContinueAsGuest,
    required this.onSignIn,
    required this.onRegister,
    super.key,
  });

  final VoidCallback onContinueAsGuest;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  static const int _mockBestScore = 252;

  late final AnimationController _entrance;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    final reduceMotion = SchedulerBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (reduceMotion) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: GameBackground()),
          SafeArea(
            child: ResponsivePageContainer(
              maxWidth: 480,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const BrandLogo(tileSize: 34),
                        const LanguageSelector(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: AppSpacing.xl),
                          _WelcomeShowcase(
                            entrance: _entrance,
                            bestScoreLabel: l10n.welcomeShowcaseRecordLabel(
                              _mockBestScore,
                            ),
                            timeLabel: l10n.welcomeShowcaseTimeValue,
                            gameOneName: l10n.welcomeShowcaseGameOneName,
                            gameTwoName: l10n.welcomeShowcaseGameTwoName,
                            gameThreeName: l10n.welcomeShowcaseGameThreeName,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          _FadeSlideIn(
                            animation: _stagger(_entrance, 0.55, 1),
                            child: Text(
                              l10n.welcomeTitle,
                              // Hardcoded, not theme-derived: this screen's
                              // GameBackground always paints the light mint
                              // palette regardless of system dark mode, so
                              // its foreground text must match rather than
                              // flip to Theme.of(context)'s dark-mode
                              // onSurface (white-on-light = invisible).
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(
                                    fontSize: 28,
                                    height: 1.15,
                                    color: AppColors.textPrimary,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _FadeSlideIn(
                            animation: _stagger(_entrance, 0.6, 1),
                            child: Text(
                              l10n.welcomeSubtitle,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PrimaryGameButton(
                          label: l10n.welcomeRegister,
                          onPressed: widget.onRegister,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SecondaryGameButton(
                          label: l10n.welcomeSignIn,
                          onPressed: widget.onSignIn,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        TextActionButton(
                          key: continueAsGuestButtonKey,
                          label: l10n.welcomeContinueAsGuest,
                          onPressed: () {
                            ref
                                .read(analyticsServiceProvider)
                                .track(AnalyticsEvent.guestModeStarted());
                            widget.onContinueAsGuest();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Maps a slice of [parent]'s 0..1 run to its own eased 0..1 curve, used to
/// stagger each showcase element's entrance off one shared controller.
Animation<double> _stagger(Animation<double> parent, double start, double end) {
  return CurvedAnimation(
    parent: parent,
    curve: Interval(start, end, curve: Curves.easeOutCubic),
  );
}

/// The layered "this is a game platform" composition shown above the
/// welcome headline (spec §4): three offset mini-game cards, a time/record
/// badge pair, a faint 3-2-1 countdown ring, and a small level/streak dot
/// row. Entirely decorative — no card is tappable.
class _WelcomeShowcase extends StatefulWidget {
  const _WelcomeShowcase({
    required this.entrance,
    required this.bestScoreLabel,
    required this.timeLabel,
    required this.gameOneName,
    required this.gameTwoName,
    required this.gameThreeName,
  });

  final Animation<double> entrance;
  final String bestScoreLabel;
  final String timeLabel;
  final String gameOneName;
  final String gameTwoName;
  final String gameThreeName;

  @override
  State<_WelcomeShowcase> createState() => _WelcomeShowcaseState();
}

class _WelcomeShowcaseState extends State<_WelcomeShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idle;
  late final bool _reduceMotion;

  @override
  void initState() {
    super.initState();
    _reduceMotion = SchedulerBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    if (!_reduceMotion) _idle.repeat(reverse: true);
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sized from available width (clamped) rather than fixed pixels, so
    // the card stack scales down on narrow phones instead of overflowing,
    // and doesn't balloon on tablets/desktop. Badges and level dots sit in
    // their own row *below* the card stack — never Positioned on top of a
    // card's own title text, which is what made the front card's title
    // unreadable in the layout this replaces.
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(240.0, 320.0);
        final frontWidth = width * 0.46;
        final frontHeight = frontWidth * 1.26;
        final sideWidth = width * 0.4;
        final sideHeight = sideWidth * 1.24;
        final cardsHeight = frontHeight + 14;
        const footerHeight = 66.0;

        return SizedBox(
          width: width,
          height: cardsHeight + footerHeight,
          child: AnimatedBuilder(
            animation: _idle,
            builder: (context, _) {
              final bob = _reduceMotion ? 0.0 : (_idle.value - 0.5) * 6;
              return Column(
                children: [
                  SizedBox(
                    height: cardsHeight,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // Faint 3-2-1 countdown ring cluster behind the
                        // stack.
                        Positioned(
                          top: 0,
                          child: _FadeSlideIn(
                            animation: _stagger(widget.entrance, 0, 0.5),
                            offset: 0,
                            child: _CountdownRings(
                              pulse: _idle.value,
                              size: frontHeight + 24,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: 24 + bob,
                          child: _FadeSlideIn(
                            animation: _stagger(widget.entrance, 0, 0.6),
                            child: Transform.rotate(
                              angle: -0.14,
                              child: GameShowcaseCard(
                                number: '02',
                                icon: Icons.route_outlined,
                                width: sideWidth,
                                height: sideHeight,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 30 - bob,
                          child: _FadeSlideIn(
                            animation: _stagger(widget.entrance, 0.05, 0.65),
                            child: Transform.rotate(
                              angle: 0.12,
                              child: GameShowcaseCard(
                                number: '03',
                                icon: Icons.person_search_outlined,
                                width: sideWidth,
                                height: sideHeight,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          child: _FadeSlideIn(
                            animation: _stagger(widget.entrance, 0.14, 0.75),
                            child: GameShowcaseCard(
                              number: '01',
                              title: widget.gameOneName,
                              icon: Icons.hub_outlined,
                              emphasized: true,
                              width: frontWidth,
                              height: frontHeight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _FadeSlideIn(
                    animation: _stagger(widget.entrance, 0.4, 0.9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TimeBadge(label: widget.timeLabel),
                        const SizedBox(width: AppSpacing.sm),
                        ScoreBadge(label: widget.bestScoreLabel),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _FadeSlideIn(
                    animation: _stagger(widget.entrance, 0.55, 1),
                    offset: 0,
                    child: const _LevelDots(filled: 3, total: 5),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _CountdownRings extends StatelessWidget {
  const _CountdownRings({required this.pulse, required this.size});

  final double pulse;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = 1 + (pulse * 0.015);
    return Transform.scale(
      scale: scale,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _ring(size, AppColors.border),
            _ring(size * 0.78, AppColors.primaryGreen.withValues(alpha: 0.35)),
            _ring(size * 0.57, AppColors.ink.withValues(alpha: 0.12)),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.4),
      ),
    );
  }
}

class _LevelDots extends StatelessWidget {
  const _LevelDots({required this.filled, required this.total});

  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: Container(
              width: i < filled ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i < filled
                    ? AppColors.primaryGreenDark
                    : AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}

/// Fades and slides [child] up as [animation] runs 0..1. A zero-duration
/// [animation] (reduced-motion callers pass an already-settled value)
/// renders at its resting state immediately, with no motion.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({
    required this.animation,
    required this.child,
    this.offset = 14,
  });

  final Animation<double> animation;
  final Widget child;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, animatedChild) {
        return Opacity(
          opacity: animation.value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - animation.value) * offset),
            child: animatedChild,
          ),
        );
      },
    );
  }
}
