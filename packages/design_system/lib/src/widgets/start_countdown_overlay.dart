import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// The full-screen "3, 2, 1, go" countdown shown once per game-screen visit,
/// just before play begins — a scrim over the whole screen with a single
/// pop-in tile that steps through `3 → 2 → 1 → [goLabel]`, then calls
/// [onFinished] so the caller can dismiss it. Takes [goLabel] as a
/// parameter (not a localization import) matching this package's existing
/// convention (see `BrandWordmark`) of staying localization-agnostic.
class StartCountdownOverlay extends StatefulWidget {
  const StartCountdownOverlay({
    required this.onFinished,
    required this.goLabel,
    super.key,
  });

  final VoidCallback onFinished;
  final String goLabel;

  static const Duration stepDuration = Duration(milliseconds: 600);

  @override
  State<StartCountdownOverlay> createState() => _StartCountdownOverlayState();
}

class _StartCountdownOverlayState extends State<StartCountdownOverlay>
    with SingleTickerProviderStateMixin {
  static const List<String> _digits = ['3', '2', '1'];

  int _stepIndex = 0;
  bool _started = false;

  // Slow, continuous rotation behind the countdown tile — the one piece
  // of decorative motion the user pointed at directly from the reference
  // material (a rotating ring behind an entry/countdown screen). Kept to
  // this one brief, transient overlay rather than any persistent
  // background, and built from our own palette, not the reference's.
  //
  // Built eagerly in `initState` (not as a lazy `late` field) — `build()`
  // can return before ever touching it (the reduced-motion branch), and a
  // lazy field's first access happening inside `dispose()` would try a
  // `vsync` ancestor lookup on an already-deactivated element and crash.
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Inherited-widget lookups (`MediaQuery.of`) must happen here, not in
    // `initState` — see `State.didChangeDependencies`'s own doc comment.
    // `_started` guards against re-triggering on a later dependency change
    // (e.g. a system text-scale change mid-countdown).
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      // No motion to show — finish on the next frame rather than
      // synchronously here, so callers can safely rely on onFinished
      // never firing before this widget has actually mounted.
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onFinished());
      return;
    }
    _scheduleNextStep();
  }

  void _scheduleNextStep() {
    Future.delayed(StartCountdownOverlay.stepDuration, () {
      if (!mounted) return;
      if (_stepIndex >= _digits.length) {
        widget.onFinished();
        return;
      }
      setState(() => _stepIndex++);
      _scheduleNextStep();
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) return const SizedBox.shrink();

    final isGo = _stepIndex >= _digits.length;
    final label = isGo ? widget.goLabel : _digits[_stepIndex];

    return Positioned.fill(
      child: Material(
        color: AppColors.ink.withValues(alpha: 0.94),
        child: Center(
          child: SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _ringController,
                  builder: (context, child) => CustomPaint(
                    size: const Size(260, 260),
                    painter: _CountdownRingPainter(
                      progress: _ringController.value,
                    ),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  key: ValueKey(_stepIndex),
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  builder: (context, t, child) => Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.rotate(
                      angle: (1 - t) * -0.14,
                      child: Transform.scale(
                        scale: 0.5 + (0.5 * t),
                        child: child,
                      ),
                    ),
                  ),
                  child: Container(
                    width: 150,
                    height: 150,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: AppColors.primaryGreen,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGreen.withValues(alpha: 0.18),
                          blurRadius: 0,
                          spreadRadius: 14,
                        ),
                      ],
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: AppColors.surface,
                        fontSize: isGo ? 32 : 56,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two faint concentric dashed rings, counter-rotating slowly behind the
/// countdown tile — deliberately subtle (low-opacity `primaryGreen`
/// strokes on the dark scrim) and confined to this one transient overlay,
/// never a persistent or full-screen background.
class _CountdownRingPainter extends CustomPainter {
  _CountdownRingPainter({required this.progress});

  /// 0..1, looping.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.stroke;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * 2 * math.pi);
    _drawDashedCircle(
      canvas,
      Offset.zero,
      size.width / 2 - 4,
      paint
        ..strokeWidth = 1.4
        ..color = AppColors.primaryGreen.withValues(alpha: 0.22),
      dash: 10,
      gap: 8,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-progress * 2 * math.pi * 0.6);
    _drawDashedCircle(
      canvas,
      Offset.zero,
      size.width / 2 - 26,
      paint
        ..strokeWidth = 1
        ..color = AppColors.primaryGreen.withValues(alpha: 0.14),
      dash: 4,
      gap: 6,
    );
    canvas.restore();
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final circumference = 2 * math.pi * radius;
    final count = (circumference / (dash + gap)).floor();
    if (count <= 0) return;
    final step = (2 * math.pi) / count;
    for (var i = 0; i < count; i++) {
      final start = i * step;
      final sweep = step * (dash / (dash + gap));
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
