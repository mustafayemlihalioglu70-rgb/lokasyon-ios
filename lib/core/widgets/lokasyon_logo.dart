import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Crisp 60 FPS vector logo for Lokasyon featuring an animating compass needle.
class LokasyonLogo extends StatelessWidget {
  final double size;
  final double compassAngle;
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final String heroTag;

  const LokasyonLogo({
    super.key,
    this.size = 100.0,
    this.compassAngle = 0.0,
    this.primaryColor = const Color(0xFF2E4A31),
    this.accentColor = const Color(0xFFD4AF37),
    this.backgroundColor = const Color(0xFFFFF8F0),
    this.heroTag = 'app_logo',
  });

  @override
  Widget build(BuildContext context) {
    final logoWidget = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: LokasyonLogoPainter(
          primaryColor: primaryColor,
          accentColor: accentColor,
          backgroundColor: backgroundColor,
          compassAngle: compassAngle,
        ),
      ),
    );

    if (heroTag.isNotEmpty) {
      return Hero(
        tag: heroTag,
        child: logoWidget,
      );
    }

    return logoWidget;
  }
}

class LokasyonLogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final double compassAngle;

  LokasyonLogoPainter({
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.compassAngle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final radius = size.width * 0.38;

    // 1. Teardrop Location Pin Outer Path
    final pinPath = Path();
    final tipY = size.height * 0.92;

    pinPath.addArc(
      Rect.fromCircle(center: center, radius: radius),
      0.62,
      4.98,
    );
    pinPath.lineTo(size.width / 2, tipY);
    pinPath.close();

    // Soft drop shadow
    canvas.drawShadow(pinPath, Colors.black.withValues(alpha: 0.18), 6.0, true);

    // Primary Body Fill
    final bodyPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(pinPath, bodyPaint);

    // Subtle Gold Outer Border Accent
    final borderPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..isAntiAlias = true;
    canvas.drawPath(pinPath, borderPaint);

    // 2. Inner White/Ivory Compass Face
    final faceRadius = radius * 0.68;
    final facePaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(center, faceRadius, facePaint);

    final faceBorderPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;
    canvas.drawCircle(center, faceRadius, faceBorderPaint);

    // 3. Compass Cardinal Ticks
    final tickPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.4)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 0; i < 8; i++) {
      final angle = i * (math.pi / 4);
      final isMajor = i % 2 == 0;
      final outerR = faceRadius - 2.5;
      final innerR = faceRadius - (isMajor ? 7.0 : 4.5);

      final p1 = center + Offset(math.cos(angle) * innerR, math.sin(angle) * innerR);
      final p2 = center + Offset(math.cos(angle) * outerR, math.sin(angle) * outerR);
      canvas.drawLine(p1, p2, tickPaint);
    }

    // 4. Rotating Compass Needle
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(compassAngle);

    final needleLength = faceRadius * 0.72;
    final needleWidth = faceRadius * 0.24;

    // North Needle Right Half (Primary Deep Forest Green)
    final northRightPath = Path()
      ..moveTo(0, -needleLength)
      ..lineTo(needleWidth / 2, 0)
      ..lineTo(0, 0)
      ..close();
    final northRightPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(northRightPath, northRightPaint);

    // North Needle Left Half (Gold Accent)
    final northLeftPath = Path()
      ..moveTo(0, -needleLength)
      ..lineTo(-needleWidth / 2, 0)
      ..lineTo(0, 0)
      ..close();
    final northLeftPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(northLeftPath, northLeftPaint);

    // South Needle (Soft Muted Tone)
    final southRightPath = Path()
      ..moveTo(0, needleLength)
      ..lineTo(needleWidth / 2, 0)
      ..lineTo(0, 0)
      ..close();
    final southRightPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(southRightPath, southRightPaint);

    final southLeftPath = Path()
      ..moveTo(0, needleLength)
      ..lineTo(-needleWidth / 2, 0)
      ..lineTo(0, 0)
      ..close();
    final southLeftPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(southLeftPath, southLeftPaint);

    // Center Gold Pivot Dot
    final pivotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(Offset.zero, 3.0, pivotPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LokasyonLogoPainter oldDelegate) {
    return oldDelegate.compassAngle != compassAngle ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
