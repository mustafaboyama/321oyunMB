import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// A circular countdown indicator for a timed game question — a ring that
/// depletes from full circle to empty as [remaining] counts down, with the
/// remaining whole seconds shown in the center. Turns solid red once 10
/// seconds or fewer remain (a hard color cutover, not an animated fade —
/// the point is an unmistakable "time is almost up" signal).
///
/// Deliberately stateless: the owning screen already owns a
/// `Timer.periodic` ticking [remaining] down and calling `setState` (the
/// same pattern every timed game screen in this app already uses for its
/// timeout logic) — this widget just paints whatever [remaining]/[total]
/// it's given on each rebuild, rather than duplicating that clock.
class CircularCountdownRing extends StatelessWidget {
  const CircularCountdownRing({
    required this.remaining,
    required this.total,
    this.size = 72,
    super.key,
  });

  final Duration remaining;
  final Duration total;
  final double size;

  static const int urgentThresholdSeconds = 10;

  @override
  Widget build(BuildContext context) {
    final totalMs = total.inMilliseconds;
    final progress = totalMs <= 0
        ? 0.0
        : (remaining.inMilliseconds / totalMs).clamp(0.0, 1.0);
    final seconds = remaining.inSeconds.clamp(0, 999);
    final isUrgent = seconds <= urgentThresholdSeconds;
    final ringColor = isUrgent ? AppColors.error : AppColors.primaryGreenDark;

    return Semantics(
      label: '$seconds seconds remaining',
      liveRegion: isUrgent,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(
            progress: progress,
            color: ringColor,
            trackColor: AppColors.border,
          ),
          child: Center(
            child: Text(
              '$seconds',
              style: TextStyle(
                fontSize: size * 0.32,
                fontWeight: FontWeight.w900,
                color: isUrgent ? AppColors.error : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.shortestSide * 0.1;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
