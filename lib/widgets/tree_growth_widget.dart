import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Pure Flutter tree growth widget with 6 stages, no Lottie dependency.
/// Stages: 1=seed, 2=sprout, 3=sapling, 4=small tree, 5=full tree, 6=blooming
class TreeGrowthWidget extends StatefulWidget {
  final int stage;
  final double size;

  const TreeGrowthWidget({
    super.key,
    required this.stage,
    this.size = 200,
  });

  @override
  State<TreeGrowthWidget> createState() => _TreeGrowthWidgetState();
}

class _TreeGrowthWidgetState extends State<TreeGrowthWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _swayController;

  @override
  void initState() {
    super.initState();
    _swayController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _swayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.06),
              blurRadius: 30,
              spreadRadius: 8,
            ),
            BoxShadow(
              color: const Color(0xFF4A9E4A).withValues(alpha: 0.05),
              blurRadius: 40,
              spreadRadius: 4,
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _swayController,
          builder: (context, child) {
            return CustomPaint(
              size: Size(widget.size, widget.size),
              painter: _TreePainter(
                stage: widget.stage.clamp(1, 6),
                sway: _swayController.value,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TreePainter extends CustomPainter {
  final int stage;
  final double sway;

  _TreePainter({required this.stage, required this.sway});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final bottom = size.height * 0.85;
    final swayOffset = sin(sway * pi) * 2;

    // Ground line
    final groundPaint = Paint()
      ..color = const Color(0xFF2D4A2D).withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - size.width * 0.3, bottom),
      Offset(cx + size.width * 0.3, bottom),
      groundPaint,
    );

    switch (stage) {
      case 1:
        _drawSeed(canvas, size, cx, bottom);
        break;
      case 2:
        _drawSprout(canvas, size, cx, bottom, swayOffset);
        break;
      case 3:
        _drawSapling(canvas, size, cx, bottom, swayOffset);
        break;
      case 4:
        _drawSmallTree(canvas, size, cx, bottom, swayOffset);
        break;
      case 5:
        _drawFullTree(canvas, size, cx, bottom, swayOffset);
        break;
      case 6:
        _drawBloomingTree(canvas, size, cx, bottom, swayOffset);
        break;
    }
  }

  void _drawSeed(Canvas canvas, Size size, double cx, double bottom) {
    // Small brown seed - Larger and lighter for visibility
    final seedPaint = Paint()..color = const Color(0xFFC6A87C);
    final seedCenter = Offset(cx, bottom - size.height * 0.08);
    canvas.drawOval(
      Rect.fromCenter(center: seedCenter, width: size.width * 0.25, height: size.height * 0.15),
      seedPaint,
    );

    // Tiny crack
    canvas.drawLine(
      Offset(cx - 3, seedCenter.dy - 4),
      Offset(cx, seedCenter.dy - 8),
      Paint()..color = const Color(0xFF5D8A5D)..strokeWidth = 1.5,
    );
  }

  void _drawSprout(Canvas canvas, Size size, double cx, double bottom, double sway) {
    final stemHeight = size.height * 0.2;
    final stemTop = bottom - stemHeight;

    // Stem
    final stemPath = Path()
      ..moveTo(cx, bottom)
      ..quadraticBezierTo(cx + sway, stemTop + stemHeight * 0.5, cx + sway * 0.5, stemTop);

    canvas.drawPath(
      stemPath,
      Paint()
        ..color = const Color(0xFF5D8A5D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    // Two tiny leaves
    _drawLeaf(canvas, cx + sway * 0.5, stemTop, size.width * 0.08, -0.4, const Color(0xFF7BC67B));
    _drawLeaf(canvas, cx + sway * 0.5, stemTop + 4, size.width * 0.06, 0.5, const Color(0xFF6BB86B));
  }

  void _drawSapling(Canvas canvas, Size size, double cx, double bottom, double sway) {
    final stemHeight = size.height * 0.35;
    final stemTop = bottom - stemHeight;

    // Stem
    final stemPath = Path()
      ..moveTo(cx, bottom)
      ..quadraticBezierTo(cx + sway, stemTop + stemHeight * 0.5, cx + sway * 0.5, stemTop);

    canvas.drawPath(
      stemPath,
      Paint()
        ..color = const Color(0xFF4A7A4A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Leaves cluster
    _drawLeafCluster(canvas, cx + sway * 0.5, stemTop, size.width * 0.15, const Color(0xFF5DA65D));
  }

  void _drawSmallTree(Canvas canvas, Size size, double cx, double bottom, double sway) {
    final trunkHeight = size.height * 0.35;
    final trunkTop = bottom - trunkHeight;

    // Trunk
    canvas.drawLine(
      Offset(cx, bottom),
      Offset(cx + sway * 0.3, trunkTop),
      Paint()
        ..color = const Color(0xFF6B4E32)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Branch left
    canvas.drawLine(
      Offset(cx + sway * 0.2, trunkTop + trunkHeight * 0.3),
      Offset(cx - size.width * 0.15 + sway, trunkTop + trunkHeight * 0.1),
      Paint()..color = const Color(0xFF6B4E32)..strokeWidth = 2..strokeCap = StrokeCap.round,
    );

    // Canopy
    _drawCanopy(canvas, cx + sway * 0.3, trunkTop - size.height * 0.05, size.width * 0.22, const Color(0xFF4A9E4A));
  }

  void _drawFullTree(Canvas canvas, Size size, double cx, double bottom, double sway) {
    final trunkHeight = size.height * 0.4;
    final trunkTop = bottom - trunkHeight;

    // Trunk
    canvas.drawLine(
      Offset(cx, bottom),
      Offset(cx + sway * 0.2, trunkTop),
      Paint()..color = const Color(0xFF5C3D22)..strokeWidth = 5..strokeCap = StrokeCap.round,
    );

    // Branches
    canvas.drawLine(
      Offset(cx + sway * 0.15, trunkTop + trunkHeight * 0.25),
      Offset(cx - size.width * 0.2 + sway, trunkTop + trunkHeight * 0.05),
      Paint()..color = const Color(0xFF5C3D22)..strokeWidth = 3..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(cx + sway * 0.15, trunkTop + trunkHeight * 0.3),
      Offset(cx + size.width * 0.2 + sway, trunkTop + trunkHeight * 0.1),
      Paint()..color = const Color(0xFF5C3D22)..strokeWidth = 2.5..strokeCap = StrokeCap.round,
    );

    // Large canopy
    _drawCanopy(canvas, cx + sway * 0.2, trunkTop - size.height * 0.08, size.width * 0.3, const Color(0xFF3D8E3D));
    _drawCanopy(canvas, cx - size.width * 0.1 + sway, trunkTop, size.width * 0.18, const Color(0xFF4A9E4A));
    _drawCanopy(canvas, cx + size.width * 0.12 + sway, trunkTop + 2, size.width * 0.16, const Color(0xFF4A9E4A));
  }

  void _drawBloomingTree(Canvas canvas, Size size, double cx, double bottom, double sway) {
    // Draw full tree base first
    _drawFullTree(canvas, size, cx, bottom, sway);

    final trunkHeight = size.height * 0.4;
    final trunkTop = bottom - trunkHeight;

    // Flowers/blooms scattered on canopy
    final rng = Random(42); // Fixed seed for consistent placement
    for (int i = 0; i < 8; i++) {
      final fx = cx + (rng.nextDouble() - 0.5) * size.width * 0.5 + sway;
      final fy = trunkTop - size.height * 0.08 + (rng.nextDouble() - 0.3) * size.height * 0.15;

      // Bloom glow
      canvas.drawCircle(
        Offset(fx, fy),
        4,
        Paint()..color = const Color(0xFFFF9ECD).withValues(alpha: 0.6)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );

      // Bloom dot
      canvas.drawCircle(
        Offset(fx, fy),
        2.5,
        Paint()..color = const Color(0xFFFF7EB6),
      );
    }
  }

  void _drawLeaf(Canvas canvas, double x, double y, double leafSize, double angle, Color color) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(leafSize * 0.5, -leafSize * 0.6, leafSize, 0)
      ..quadraticBezierTo(leafSize * 0.5, leafSize * 0.3, 0, 0);

    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  void _drawLeafCluster(Canvas canvas, double x, double y, double radius, Color color) {
    canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    canvas.drawCircle(Offset(x - radius * 0.5, y + radius * 0.3), radius * 0.7, Paint()..color = color.withValues(alpha: 0.9));
    canvas.drawCircle(Offset(x + radius * 0.5, y + radius * 0.2), radius * 0.6, Paint()..color = color.withValues(alpha: 0.85));
  }

  void _drawCanopy(Canvas canvas, double x, double y, double radius, Color color) {
    // Soft shadow under canopy
    canvas.drawCircle(
      Offset(x, y + 2),
      radius,
      Paint()..color = Colors.black.withValues(alpha: 0.15)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TreePainter oldDelegate) {
    return oldDelegate.stage != stage || oldDelegate.sway != sway;
  }
}
