import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Modern halo ring timer that visually represents streak progress.
/// The ring brightness and thickness scale with streak level.
class DualRingStreakTimer extends StatefulWidget {
  final int currentDays;
  final int hours;
  final int minutes;
  final int seconds;
  final double size;

  const DualRingStreakTimer({
    super.key,
    required this.currentDays,
    this.hours = 0,
    this.minutes = 0,
    this.seconds = 0,
    this.size = 220,
  });

  @override
  State<DualRingStreakTimer> createState() => _DualRingStreakTimerState();
}

class _DualRingStreakTimerState extends State<DualRingStreakTimer>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  /// Returns a streak level from 0.0 to 1.0 based on days
  double get _streakLevel {
    if (widget.currentDays >= 365) return 1.0;
    if (widget.currentDays >= 180) return 0.85;
    if (widget.currentDays >= 90) return 0.7;
    if (widget.currentDays >= 30) return 0.55;
    if (widget.currentDays >= 7) return 0.4;
    if (widget.currentDays >= 1) return 0.25;
    return 0.1;
  }

  String get _motivationText {
    if (widget.currentDays >= 365) return 'Unbreakable';
    if (widget.currentDays >= 180) return 'Unstoppable';
    if (widget.currentDays >= 90) return 'Warrior';
    if (widget.currentDays >= 30) return 'Rising';
    if (widget.currentDays >= 7) return 'Growing';
    if (widget.currentDays >= 1) return 'Stay Strong';
    return 'Begin Today';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _HaloRingPainter(
            streakLevel: _streakLevel,
            glowIntensity: _glowAnimation.value,
            days: widget.currentDays,
          ),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.currentDays}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: widget.size * 0.28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -2,
                      color: AppTheme.textPrimary,
                      height: 1.0,
                    ),
                  ),
                  SizedBox(height: widget.size * 0.02),
                  Text(
                    widget.currentDays == 1 ? 'Day Clean' : 'Days Clean',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: widget.size * 0.065,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  SizedBox(height: widget.size * 0.04),
                  // Time display
                  Text(
                    '${widget.hours.toString().padLeft(2, '0')}:${widget.minutes.toString().padLeft(2, '0')}:${widget.seconds.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: widget.size * 0.075,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.textTertiary,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: widget.size * 0.04),
                  // Motivation label
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: AppTheme.primary.withValues(alpha: 0.12),
                    ),
                    child: Text(
                      _motivationText,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: widget.size * 0.055,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HaloRingPainter extends CustomPainter {
  final double streakLevel; // 0.0 - 1.0
  final double glowIntensity; // 0.0 - 1.0
  final int days;

  _HaloRingPainter({
    required this.streakLevel,
    required this.glowIntensity,
    required this.days,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;

    // ----- Background ring (track) -----
    final trackPaint = Paint()
      ..color = AppTheme.surfaceElevated.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // ----- Progress arc -----
    // Map streak to progress (7 days = full ring, then resets per milestone)
    double progress;
    if (days == 0) {
      progress = 0;
    } else if (days < 7) {
      progress = days / 7;
    } else if (days < 30) {
      progress = (days - 7) / (30 - 7);
    } else if (days < 90) {
      progress = (days - 30) / (90 - 30);
    } else if (days < 180) {
      progress = (days - 90) / (180 - 90);
    } else if (days < 365) {
      progress = (days - 180) / (365 - 180);
    } else {
      progress = 1.0;
    }

    final ringWidth = 4 + (streakLevel * 6); // 4 to 10 thickness
    final sweepAngle = progress * 2 * math.pi;

    // Glow effect behind the progress arc
    if (streakLevel > 0.1) {
      final glowPaint = Paint()
        ..color = AppTheme.primary.withValues(alpha: 0.15 * glowIntensity * streakLevel)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth + 16
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        glowPaint,
      );
    }

    // Main progress gradient arc
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: -math.pi / 2 + 2 * math.pi,
        colors: [
          AppTheme.primary.withValues(alpha: 0.4 + streakLevel * 0.6),
          AppTheme.primaryLight,
          AppTheme.primary,
        ],
        stops: const [0.0, 0.5, 1.0],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    // ----- Tip dot at the end of the arc -----
    if (progress > 0.01) {
      final tipAngle = -math.pi / 2 + sweepAngle;
      final tipX = center.dx + radius * math.cos(tipAngle);
      final tipY = center.dy + radius * math.sin(tipAngle);

      // Tip glow
      final tipGlowPaint = Paint()
        ..color = AppTheme.primaryLight.withValues(alpha: 0.4 * glowIntensity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(Offset(tipX, tipY), ringWidth * 0.8, tipGlowPaint);

      // Tip dot
      final tipPaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(tipX, tipY), ringWidth * 0.5, tipPaint);
    }
  }

  @override
  bool shouldRepaint(_HaloRingPainter oldDelegate) =>
      oldDelegate.streakLevel != streakLevel ||
      oldDelegate.glowIntensity != glowIntensity ||
      oldDelegate.days != days;
}
