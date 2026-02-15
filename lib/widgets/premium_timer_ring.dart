import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Premium circular progress ring timer with gradient stroke, glow, and center time display.
class PremiumTimerRing extends StatefulWidget {
  final int currentDays;
  final int hours;
  final int minutes;
  final int seconds;
  final double size;

  const PremiumTimerRing({
    super.key,
    required this.currentDays,
    required this.hours,
    required this.minutes,
    required this.seconds,
    this.size = 240,
  });

  @override
  State<PremiumTimerRing> createState() => _PremiumTimerRingState();
}

class _PremiumTimerRingState extends State<PremiumTimerRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  double _getProgress() {
    const milestones = [0, 7, 14, 30, 60, 90, 180, 365];
    final days = widget.currentDays;

    for (int i = 0; i < milestones.length - 1; i++) {
      if (days < milestones[i + 1]) {
        final rangeStart = milestones[i];
        final rangeEnd = milestones[i + 1];
        final segmentProgress = (days - rangeStart) / (rangeEnd - rangeStart);
        return (i + segmentProgress) / (milestones.length - 1);
      }
    }
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final progress = _getProgress();

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final pulse = _pulseAnimation.value;
          return Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.08 + pulse * 0.08),
                  blurRadius: 30 + pulse * 15,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: AppTheme.accent.withValues(alpha: 0.04 + pulse * 0.04),
                  blurRadius: 50 + pulse * 10,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: child,
          );
        },
        child: CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _TimerRingPainter(progress: progress),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Day counter
                Text(
                  '${widget.currentDays}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: widget.size * 0.24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -2,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.currentDays == 1 ? 'DAY' : 'DAYS',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: widget.size * 0.055,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textTertiary,
                    letterSpacing: 3,
                  ),
                ),
                SizedBox(height: widget.size * 0.04),
                // Time display
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Text(
                    '${_pad(widget.hours)}:${_pad(widget.minutes)}:${_pad(widget.seconds)}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: widget.size * 0.058,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                      letterSpacing: 2,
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

  String _pad(int n) => n.toString().padLeft(2, '0');
}

class _TimerRingPainter extends CustomPainter {
  final double progress;

  _TimerRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;
    const strokeWidth = 8.0;
    const startAngle = -pi / 2;
    final sweepAngle = 2 * pi * progress;

    // Background track
    final bgPaint = Paint()
      ..color = AppTheme.surfaceElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Subtle tick marks — only 12 hour marks
    for (int i = 0; i < 12; i++) {
      final angle = (2 * pi / 12) * i - pi / 2;
      final outerR = radius + 14;
      final innerR = outerR - 6;

      final start = Offset(
        center.dx + innerR * cos(angle),
        center.dy + innerR * sin(angle),
      );
      final end = Offset(
        center.dx + outerR * cos(angle),
        center.dy + outerR * sin(angle),
      );

      canvas.drawLine(
        start,
        end,
        Paint()
          ..color = AppTheme.textTertiary.withValues(alpha: 0.3)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Gradient progress arc
    if (progress > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);

      final gradientPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          startAngle: 0,
          endAngle: 2 * pi,
          colors: [
            Color(0xFF8B7FF4),
            Color(0xFF6366F1),
            Color(0xFF4ECDC4),
            Color(0xFF34D399),
            Color(0xFF8B7FF4),
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ).createShader(rect);

      canvas.drawArc(rect, startAngle, sweepAngle, false, gradientPaint);

      // End dot
      final endAngle = startAngle + sweepAngle;
      final dotX = center.dx + radius * cos(endAngle);
      final dotY = center.dy + radius * sin(endAngle);
      final dotCenter = Offset(dotX, dotY);

      // Glow
      canvas.drawCircle(
        dotCenter,
        10,
        Paint()
          ..color = const Color(0xFF4ECDC4).withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      // Dot
      canvas.drawCircle(
        dotCenter,
        4.5,
        Paint()..color = const Color(0xFF4ECDC4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
