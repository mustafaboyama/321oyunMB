import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Shared decorative backdrop used behind marketing/game-flavored screens
/// (welcome, and later tutorial/home hero sections). Layers a soft mint
/// gradient with very-low-opacity "signature" motifs — concentric 3-2-1
/// rings, a scatter of tactics dots/lines, and two abstract card
/// silhouettes — so the screen reads as a game without a full-bleed pitch
/// or ball illustration.
///
/// Always non-interactive ([IgnorePointer]) so decoration never steals
/// touches, and the ring/dot motion respects the platform's
/// "reduce motion" accessibility setting.
class GameBackground extends StatefulWidget {
  const GameBackground({super.key});

  @override
  State<GameBackground> createState() => _GameBackgroundState();
}

class _GameBackgroundState extends State<GameBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return IgnorePointer(
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.background, AppColors.backgroundSecondary],
                ),
              ),
            ),
            Positioned(
              right: -70,
              top: -90,
              child: _glow(260, AppColors.primaryGreen, 0.1),
            ),
            Positioned(
              left: -60,
              bottom: -80,
              child: _glow(220, AppColors.primaryGreenDark, 0.07),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _GameBackgroundPainter(
                  progress: reduceMotion ? 0 : _controller.value,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glow(double size, Color color, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

class _GameBackgroundPainter extends CustomPainter {
  _GameBackgroundPainter({required this.progress});

  /// 0..1, looping. Drives the slow ring rotation and dot drift; frozen at
  /// 0 when the platform requests reduced motion.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    _paintRings(canvas, size);
    _paintTactics(canvas, size);
    _paintCardSilhouettes(canvas, size);
  }

  void _paintRings(Canvas canvas, Size size) {
    // Anchored lower and further right than the header row (logo +
    // language selector live in the very top strip) so the ring cluster
    // doesn't visually collide with that UI chrome.
    final center = Offset(size.width * 0.78, size.height * 0.34);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.ink.withValues(alpha: 0.05);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * 2 * math.pi);
    paint.strokeWidth = 1.2;
    _drawDashedCircle(canvas, Offset.zero, 80, paint, dash: 3, gap: 9);
    canvas.restore();

    canvas.drawCircle(
      center,
      58,
      paint
        ..strokeWidth = 1.2
        ..color = AppColors.ink.withValues(alpha: 0.06),
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-progress * 2 * math.pi * 0.6);
    _drawDashedCircle(
      canvas,
      Offset.zero,
      100,
      paint
        ..strokeWidth = 1
        ..color = AppColors.primaryGreenDark.withValues(alpha: 0.08),
      dash: 14,
      gap: 10,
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

  void _paintTactics(Canvas canvas, Size size) {
    final drift = math.sin(progress * 2 * math.pi) * 5;
    final dots = <Offset>[
      Offset(size.width * 0.1, size.height * 0.32 + drift),
      Offset(size.width * 0.24, size.height * 0.28 - drift),
      Offset(size.width * 0.4, size.height * 0.34 + drift * 0.6),
      Offset(size.width * 0.86, size.height * 0.62 - drift * 0.6),
      Offset(size.width * 0.7, size.height * 0.7 + drift),
    ];
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.ink.withValues(alpha: 0.06);
    final dotPaint = Paint()..color = AppColors.ink.withValues(alpha: 0.12);

    final path = Path()..moveTo(dots[0].dx, dots[0].dy);
    for (final dot in dots.skip(1).take(2)) {
      path.lineTo(dot.dx, dot.dy);
    }
    canvas.drawPath(path, linePaint);
    for (final dot in dots.take(3)) {
      canvas.drawCircle(dot, 2.6, dotPaint);
    }

    final path2 = Path()..moveTo(dots[3].dx, dots[3].dy);
    path2.lineTo(dots[4].dx, dots[4].dy);
    canvas.drawPath(path2, linePaint);
    for (final dot in dots.skip(3)) {
      canvas.drawCircle(dot, 2.4, dotPaint);
    }
  }

  void _paintCardSilhouettes(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.ink.withValues(alpha: 0.02);

    canvas.save();
    canvas.translate(size.width * -0.06, size.height * 0.78);
    canvas.rotate(-0.24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 96, 132),
        const Radius.circular(18),
      ),
      paint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(size.width * 0.86, size.height * 0.06);
    canvas.rotate(0.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 88, 120),
        const Radius.circular(18),
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GameBackgroundPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
