import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A beautiful custom-painted plant that grows through 6 stages.
/// Each stage adds more complexity: seed → sprout → small plant → growing tree → full tree → blooming tree.
///
/// If a Lottie animation JSON path is provided, it will use that instead.
/// Otherwise, falls back to the built-in CustomPaint tree.
class PlantGrowthAnimation extends StatefulWidget {
  /// The growth stage (1–6)
  final int stage;

  /// The size of the animation area
  final double size;

  /// Optional Lottie JSON asset path (e.g., 'assets/animations/plants/tree/stage_1.json')
  final String? lottieAssetPath;

  const PlantGrowthAnimation({
    super.key,
    required this.stage,
    this.size = 120,
    this.lottieAssetPath,
  });

  @override
  State<PlantGrowthAnimation> createState() => _PlantGrowthAnimationState();
}

class _PlantGrowthAnimationState extends State<PlantGrowthAnimation>
    with TickerProviderStateMixin {
  late AnimationController _growController;
  late AnimationController _swayController;
  late AnimationController _particleController;
  late Animation<double> _growAnimation;
  late Animation<double> _swayAnimation;

  @override
  void initState() {
    super.initState();

    // Growth animation (plays once when stage changes)
    _growController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _growAnimation = CurvedAnimation(
      parent: _growController,
      curve: Curves.easeOutBack,
    );

    // Subtle sway animation (continuous)
    _swayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    _swayAnimation = Tween<double>(begin: -0.02, end: 0.02).animate(
      CurvedAnimation(parent: _swayController, curve: Curves.easeInOut),
    );

    // Particle sparkle animation (continuous)
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _growController.forward();
  }

  @override
  void didUpdateWidget(PlantGrowthAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage != widget.stage) {
      _growController.reset();
      _growController.forward();
    }
  }

  @override
  void dispose() {
    _growController.dispose();
    _swayController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_growAnimation, _swayAnimation, _particleController]),
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _TreePainter(
              stage: widget.stage,
              growProgress: _growAnimation.value,
              swayAngle: _swayAnimation.value,
              particleProgress: _particleController.value,
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter that draws a beautiful tree growing through 6 stages:
/// 1. Seed/soil mound
/// 2. Tiny sprout with 2 leaves
/// 3. Small sapling with thin trunk
/// 4. Growing tree with branches
/// 5. Full tree with leafy canopy
/// 6. Blooming tree with flowers & glow particles
class _TreePainter extends CustomPainter {
  final int stage;
  final double growProgress;
  final double swayAngle;
  final double particleProgress;

  _TreePainter({
    required this.stage,
    required this.growProgress,
    required this.swayAngle,
    required this.particleProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final groundY = size.height * 0.88;

    // Save canvas and apply sway
    canvas.save();
    canvas.translate(centerX, groundY);
    canvas.rotate(swayAngle * (stage > 2 ? 1.0 : 0.3));
    canvas.translate(-centerX, -groundY);

    // Draw ground/soil
    _drawGround(canvas, size, centerX, groundY);

    // Draw tree based on stage
    switch (stage.clamp(1, 6)) {
      case 1:
        _drawSeed(canvas, size, centerX, groundY);
        break;
      case 2:
        _drawSprout(canvas, size, centerX, groundY);
        break;
      case 3:
        _drawSapling(canvas, size, centerX, groundY);
        break;
      case 4:
        _drawGrowingTree(canvas, size, centerX, groundY);
        break;
      case 5:
        _drawFullTree(canvas, size, centerX, groundY);
        break;
      case 6:
        _drawBloomingTree(canvas, size, centerX, groundY);
        _drawParticles(canvas, size, centerX, groundY);
        break;
    }

    canvas.restore();
  }

  void _drawGround(Canvas canvas, Size size, double cx, double gy) {
    final groundPaint = Paint()
      ..color = const Color(0xFF2D5016).withValues(alpha: 0.4 * growProgress)
      ..style = PaintingStyle.fill;

    // Small grass hill
    final groundPath = Path()
      ..moveTo(cx - size.width * 0.35, gy)
      ..quadraticBezierTo(cx, gy - 6 * growProgress, cx + size.width * 0.35, gy)
      ..lineTo(cx + size.width * 0.35, gy + 4)
      ..lineTo(cx - size.width * 0.35, gy + 4)
      ..close();

    canvas.drawPath(groundPath, groundPaint);

    // Small grass blades
    if (stage >= 2) {
      final grassPaint = Paint()
        ..color = const Color(0xFF4CAF50).withValues(alpha: 0.5 * growProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;

      for (int i = -3; i <= 3; i++) {
        final x = cx + i * 8.0;
        final h = 4.0 + (i.abs() % 2) * 3.0;
        canvas.drawLine(
          Offset(x, gy),
          Offset(x + swayAngle * 20, gy - h * growProgress),
          grassPaint,
        );
      }
    }
  }

  void _drawSeed(Canvas canvas, Size size, double cx, double gy) {
    final seedPaint = Paint()
      ..color = Color.lerp(
        const Color(0xFF8B5E3C),
        const Color(0xFF6D4C28),
        growProgress,
      )!
      ..style = PaintingStyle.fill;

    // Seed (small oval)
    final seedSize = 6.0 * growProgress;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, gy - seedSize / 2),
        width: seedSize * 1.2,
        height: seedSize,
      ),
      seedPaint,
    );

    // Tiny crack line showing it's about to sprout
    if (growProgress > 0.7) {
      final crackPaint = Paint()
        ..color = const Color(0xFF66BB6A).withValues(alpha: (growProgress - 0.7) * 3.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      canvas.drawLine(
        Offset(cx, gy - seedSize),
        Offset(cx, gy - seedSize - 3 * (growProgress - 0.7) * 3.3),
        crackPaint,
      );
    }
  }

  void _drawSprout(Canvas canvas, Size size, double cx, double gy) {
    final stemHeight = 20.0 * growProgress;

    // Stem
    final stemPaint = Paint()
      ..color = const Color(0xFF66BB6A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final stemPath = Path()
      ..moveTo(cx, gy)
      ..quadraticBezierTo(cx + 2, gy - stemHeight * 0.5, cx, gy - stemHeight);
    canvas.drawPath(stemPath, stemPaint);

    // Two small leaves
    if (growProgress > 0.4) {
      final leafProgress = ((growProgress - 0.4) / 0.6).clamp(0.0, 1.0);
      _drawLeaf(canvas, cx, gy - stemHeight, -0.5, 8 * leafProgress, const Color(0xFF81C784));
      _drawLeaf(canvas, cx, gy - stemHeight, 0.5, 8 * leafProgress, const Color(0xFF66BB6A));
    }
  }

  void _drawSapling(Canvas canvas, Size size, double cx, double gy) {
    final trunkHeight = 40.0 * growProgress;

    // Trunk
    final trunkPaint = Paint()
      ..color = const Color(0xFF8B5E3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(cx, gy), Offset(cx, gy - trunkHeight), trunkPaint);

    // Small branches with leaves
    if (growProgress > 0.3) {
      final bp = ((growProgress - 0.3) / 0.7).clamp(0.0, 1.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.6, -1, 14 * bp, 2.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.8, 1, 12 * bp, 2.0);

      // Leaves on branches
      if (bp > 0.5) {
        final lp = ((bp - 0.5) / 0.5).clamp(0.0, 1.0);
        _drawLeaf(canvas, cx - 14 * bp, gy - trunkHeight * 0.6 - 6, -0.3, 10 * lp, const Color(0xFF66BB6A));
        _drawLeaf(canvas, cx + 12 * bp, gy - trunkHeight * 0.8 - 5, 0.3, 9 * lp, const Color(0xFF81C784));
      }
    }

    // Top leaves
    if (growProgress > 0.6) {
      final tp = ((growProgress - 0.6) / 0.4).clamp(0.0, 1.0);
      _drawLeaf(canvas, cx, gy - trunkHeight, -0.4, 12 * tp, const Color(0xFF4CAF50));
      _drawLeaf(canvas, cx, gy - trunkHeight, 0.4, 11 * tp, const Color(0xFF66BB6A));
    }
  }

  void _drawGrowingTree(Canvas canvas, Size size, double cx, double gy) {
    final trunkHeight = 55.0 * growProgress;

    // Thicker trunk
    final trunkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [const Color(0xFF6D4C28), const Color(0xFF8B5E3C)],
      ).createShader(Rect.fromLTWH(cx - 3, gy - trunkHeight, 6, trunkHeight))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(cx, gy), Offset(cx, gy - trunkHeight), trunkPaint);

    // Multiple branches
    if (growProgress > 0.2) {
      final bp = ((growProgress - 0.2) / 0.8).clamp(0.0, 1.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.4, -1, 18 * bp, 2.5);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.55, 1, 20 * bp, 2.5);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.7, -1, 15 * bp, 2.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.85, 1, 12 * bp, 2.0);
    }

    // Leafy clusters
    if (growProgress > 0.4) {
      final lp = ((growProgress - 0.4) / 0.6).clamp(0.0, 1.0);
      _drawLeafCluster(canvas, cx - 16, gy - trunkHeight * 0.45, 14 * lp, const Color(0xFF4CAF50));
      _drawLeafCluster(canvas, cx + 18, gy - trunkHeight * 0.6, 16 * lp, const Color(0xFF66BB6A));
      _drawLeafCluster(canvas, cx - 12, gy - trunkHeight * 0.75, 12 * lp, const Color(0xFF81C784));
      _drawLeafCluster(canvas, cx, gy - trunkHeight - 4, 18 * lp, const Color(0xFF4CAF50));
    }
  }

  void _drawFullTree(Canvas canvas, Size size, double cx, double gy) {
    final trunkHeight = 65.0 * growProgress;

    // Strong trunk
    final trunkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [const Color(0xFF5D4037), const Color(0xFF8B5E3C)],
      ).createShader(Rect.fromLTWH(cx - 4, gy - trunkHeight, 8, trunkHeight))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(cx, gy), Offset(cx, gy - trunkHeight), trunkPaint);

    // Many branches
    if (growProgress > 0.15) {
      final bp = ((growProgress - 0.15) / 0.85).clamp(0.0, 1.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.35, -1, 22 * bp, 3.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.5, 1, 25 * bp, 3.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.65, -1, 18 * bp, 2.5);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.78, 1, 15 * bp, 2.0);
      _drawBranch(canvas, cx, gy - trunkHeight * 0.88, -1, 10 * bp, 1.5);
    }

    // Full canopy
    if (growProgress > 0.3) {
      final cp = ((growProgress - 0.3) / 0.7).clamp(0.0, 1.0);
      _drawCanopy(canvas, cx, gy - trunkHeight * 0.55, 35 * cp, 25 * cp);
    }
  }

  void _drawBloomingTree(Canvas canvas, Size size, double cx, double gy) {
    final trunkHeight = 68.0 * growProgress;

    // Mature trunk
    final trunkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [const Color(0xFF4E342E), const Color(0xFF795548)],
      ).createShader(Rect.fromLTWH(cx - 4, gy - trunkHeight, 8, trunkHeight))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(cx, gy), Offset(cx, gy - trunkHeight), trunkPaint);

    // Many branches
    final bp = growProgress;
    _drawBranch(canvas, cx, gy - trunkHeight * 0.35, -1, 24 * bp, 3.5);
    _drawBranch(canvas, cx, gy - trunkHeight * 0.48, 1, 28 * bp, 3.0);
    _drawBranch(canvas, cx, gy - trunkHeight * 0.6, -1, 20 * bp, 2.5);
    _drawBranch(canvas, cx, gy - trunkHeight * 0.73, 1, 16 * bp, 2.0);
    _drawBranch(canvas, cx, gy - trunkHeight * 0.85, -1, 12 * bp, 1.5);

    // Full canopy with gradient
    _drawCanopy(canvas, cx, gy - trunkHeight * 0.55, 38 * bp, 28 * bp);

    // Flowers / blossoms
    _drawBlossoms(canvas, cx, gy - trunkHeight * 0.55, 38 * bp, 28 * bp);
  }

  void _drawBranch(Canvas canvas, double x, double y, int direction, double length, double width) {
    final branchPaint = Paint()
      ..color = const Color(0xFF8B5E3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    final endX = x + direction * length;
    final endY = y - length * 0.4;

    final path = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + direction * length * 0.3, y - length * 0.1, endX, endY);
    canvas.drawPath(path, branchPaint);
  }

  void _drawLeaf(Canvas canvas, double x, double y, double angle, double size, Color color) {
    final leafPaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);

    final leafPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(size * 0.5, -size * 0.6, size, 0)
      ..quadraticBezierTo(size * 0.5, size * 0.3, 0, 0);

    canvas.drawPath(leafPath, leafPaint);
    canvas.restore();
  }

  void _drawLeafCluster(Canvas canvas, double x, double y, double radius, Color color) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    // Draw overlapping circles to form a cluster
    canvas.drawCircle(Offset(x, y), radius * 0.6, paint);
    canvas.drawCircle(Offset(x - radius * 0.35, y + radius * 0.2), radius * 0.5, paint);
    canvas.drawCircle(Offset(x + radius * 0.35, y + radius * 0.15), radius * 0.5, paint);
    canvas.drawCircle(Offset(x, y - radius * 0.3), radius * 0.45, paint);
  }

  void _drawCanopy(Canvas canvas, double cx, double cy, double rx, double ry) {
    // Multi-layered canopy for depth
    final colors = [
      const Color(0xFF388E3C).withValues(alpha: 0.5),
      const Color(0xFF4CAF50).withValues(alpha: 0.6),
      const Color(0xFF66BB6A).withValues(alpha: 0.5),
    ];

    for (int i = 0; i < 3; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.fill;

      final offsetX = (i - 1) * rx * 0.25;
      final offsetY = (i == 1 ? -ry * 0.15 : 0.0);

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + offsetX, cy + offsetY),
          width: rx * (1.0 + i * 0.15),
          height: ry * (0.9 + i * 0.1),
        ),
        paint,
      );
    }
  }

  void _drawBlossoms(Canvas canvas, double cx, double cy, double rx, double ry) {
    final random = math.Random(42); // Fixed seed for consistent positions
    final blossomColors = [
      const Color(0xFFFF80AB),
      const Color(0xFFFF4081),
      const Color(0xFFE040FB),
      const Color(0xFFFF6090),
      AppTheme.primary.withValues(alpha: 0.8),
    ];

    for (int i = 0; i < 12; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final dist = random.nextDouble() * 0.8;
      final bx = cx + math.cos(angle) * rx * dist;
      final by = cy + math.sin(angle) * ry * dist;
      final bSize = 2.0 + random.nextDouble() * 2.5;

      final color = blossomColors[i % blossomColors.length];
      final paint = Paint()
        ..color = color.withValues(alpha: 0.8)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(bx, by), bSize, paint);

      // Tiny glow
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(bx, by), bSize + 1, glowPaint);
    }
  }

  void _drawParticles(Canvas canvas, Size size, double cx, double gy) {
    final random = math.Random(7);

    for (int i = 0; i < 6; i++) {
      final baseAngle = (i / 6.0) * math.pi * 2;
      final angle = baseAngle + particleProgress * math.pi * 2;
      final dist = 30.0 + math.sin(particleProgress * math.pi * 2 + i) * 15;

      final px = cx + math.cos(angle) * dist;
      final py = gy - size.height * 0.45 + math.sin(angle) * dist * 0.5;

      final opacity = (math.sin(particleProgress * math.pi * 2 + i * 1.2) + 1) / 2 * 0.6;

      final particlePaint = Paint()
        ..color = AppTheme.primary.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(px, py), 1.5 + random.nextDouble(), particlePaint);

      // Glow
      final glowPaint = Paint()
        ..color = AppTheme.accent.withValues(alpha: opacity * 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(Offset(px, py), 3, glowPaint);
    }
  }

  @override
  bool shouldRepaint(_TreePainter oldDelegate) {
    return oldDelegate.stage != stage ||
        oldDelegate.growProgress != growProgress ||
        oldDelegate.swayAngle != swayAngle ||
        oldDelegate.particleProgress != particleProgress;
  }
}
