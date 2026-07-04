import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Extremely subtle organic map lines with ~4% opacity moving slowly to create depth (Apple Journal style).
class OrganicMapLines extends StatefulWidget {
  final Color lineColor;

  const OrganicMapLines({
    super.key,
    this.lineColor = const Color(0xFF2E4A31),
  });

  @override
  State<OrganicMapLines> createState() => _OrganicMapLinesState();
}

class _OrganicMapLinesState extends State<OrganicMapLines> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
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
        return CustomPaint(
          painter: OrganicMapLinesPainter(
            progress: _controller.value,
            lineColor: widget.lineColor,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class OrganicMapLinesPainter extends CustomPainter {
  final double progress;
  final Color lineColor;

  OrganicMapLinesPainter({
    required this.progress,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.04) // ~4% opacity
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..isAntiAlias = true;

    final phase = progress * 2 * math.pi;

    // Draw 6 smooth organic topographic contour lines
    for (int i = 0; i < 6; i++) {
      final yOffset = size.height * (0.10 + i * 0.16);
      final path = Path();

      final p1 = Offset(0, yOffset + math.sin(phase + i * 1.2) * 16);
      final control1 = Offset(size.width * 0.32, yOffset + math.cos(phase * 0.7 + i * 1.8) * 30);
      final control2 = Offset(size.width * 0.68, yOffset + math.sin(phase * 1.1 + i * 1.4) * 30);
      final p2 = Offset(size.width, yOffset + math.cos(phase + i * 2.2) * 16);

      path.moveTo(p1.dx, p1.dy);
      path.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, p2.dx, p2.dy);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant OrganicMapLinesPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.lineColor != lineColor;
  }
}
