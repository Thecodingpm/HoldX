import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Calm breathing circle animation for urge intervention
/// Expands on inhale, contracts on exhale
class BreathingCircle extends StatefulWidget {
  final double size;
  final Duration inhaleDuration;
  final Duration exhaleDuration;
  final VoidCallback? onCycleComplete;

  const BreathingCircle({
    super.key,
    this.size = 200,
    this.inhaleDuration = const Duration(milliseconds: 4000),
    this.exhaleDuration = const Duration(milliseconds: 4000),
    this.onCycleComplete,
  });

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  bool _isInhaling = true;

  @override
  void initState() {
    super.initState();
    
    final totalDuration = widget.inhaleDuration + widget.exhaleDuration;
    
    _controller = AnimationController(
      vsync: this,
      duration: totalDuration,
    );

    // Scale: 0.6 -> 1.0 -> 0.6
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.6, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: widget.inhaleDuration.inMilliseconds.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.6)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: widget.exhaleDuration.inMilliseconds.toDouble(),
      ),
    ]).animate(_controller);

    // Glow intensity follows scale
    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.3, end: 0.8)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: widget.inhaleDuration.inMilliseconds.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.8, end: 0.3)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: widget.exhaleDuration.inMilliseconds.toDouble(),
      ),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onCycleComplete?.call();
        _controller.forward(from: 0.0);
      }
    });

    // Track inhale/exhale state for text
    _controller.addListener(() {
      final progress = _controller.value;
      final inhaleRatio = widget.inhaleDuration.inMilliseconds /
          (widget.inhaleDuration.inMilliseconds + widget.exhaleDuration.inMilliseconds);
      
      final shouldBeInhaling = progress < inhaleRatio;
      if (shouldBeInhaling != _isInhaling) {
        setState(() {
          _isInhaling = shouldBeInhaling;
        });
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Breathing circle
            Container(
              width: widget.size,
              height: widget.size,
              alignment: Alignment.center,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: widget.size * 0.8,
                  height: widget.size * 0.8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha: _glowAnimation.value),
                        AppTheme.accent.withValues(alpha: _glowAnimation.value * 0.5),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: _glowAnimation.value * 0.4),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.6),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Breathe in/out text
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _isInhaling ? 'Breathe in' : 'Breathe out',
                key: ValueKey(_isInhaling),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Simple ring progress indicator for timer
class BreathingProgress extends StatelessWidget {
  final double progress; // 0.0 - 1.0
  final double size;
  final double strokeWidth;

  const BreathingProgress({
    super.key,
    required this.progress,
    this.size = 280,
    this.strokeWidth = 6,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ProgressRingPainter(
        progress: progress,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;

  _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2 - 8;

    // Background ring
    final bgPaint = Paint()
      ..color = AppTheme.surfaceElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    if (progress > 0) {
      // Progress ring
      final rect = Rect.fromCircle(center: center, radius: radius);
      final gradient = SweepGradient(
        colors: [const Color(0xFF34C759), const Color(0xFF7AE582)],
        startAngle: -math.pi / 2,
        endAngle: -math.pi / 2 + (2 * math.pi * progress),
      );

      final progressPaint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
