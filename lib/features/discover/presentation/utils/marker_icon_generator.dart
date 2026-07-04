import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Minimalist, high-performance custom map pin icon generator.
class MarkerIconGenerator {
  MarkerIconGenerator._();

  static final Map<String, BitmapDescriptor> _cache = {};
  static final Map<int, BitmapDescriptor> _clusterCache = {};

  /// Returns a cached icon for the specified key (e.g. 'memory', 'event', 'business', 'sponsored', 'user', 'selected').
  static BitmapDescriptor getIcon(String key) {
    return _cache[key] ?? BitmapDescriptor.defaultMarker;
  }

  /// Initializes the static cache with pre-compiled custom minimalist marker icons.
  static Future<void> init() async {
    if (_cache.isNotEmpty) return;

    // Memory Pin (Emerald Green)
    _cache['memory'] = await _generateMinimalistPin(
      pinColor: const Color(0xFF10B981),
      iconData: Icons.photo_camera_rounded,
    );

    // Event Pin (Royal Indigo / Violet)
    _cache['event'] = await _generateMinimalistPin(
      pinColor: const Color(0xFF6366F1),
      iconData: Icons.event_rounded,
    );

    // Business Pin (Sapphire Blue)
    final businessPin = await _generateMinimalistPin(
      pinColor: const Color(0xFF2563EB),
      iconData: Icons.storefront_rounded,
    );
    _cache['business'] = businessPin;
    _cache['prominentBusiness'] = businessPin;
    _cache['business_registered'] = businessPin;

    // Sponsored Pin (Golden Amber)
    final sponsoredPin = await _generateMinimalistPin(
      pinColor: const Color(0xFFF59E0B),
      iconData: Icons.star_rounded,
    );
    _cache['sponsored'] = sponsoredPin;
    _cache['sponsoredBusiness'] = sponsoredPin;

    // User Current Location Pin (Electric Cyan)
    _cache['user'] = await _generateMinimalistPin(
      pinColor: const Color(0xFF0EA5E9),
      iconData: Icons.my_location_rounded,
    );

    // Selected Pin (Flame Orange)
    _cache['selected'] = await _generateMinimalistPin(
      pinColor: const Color(0xFFF97316),
      iconData: Icons.place_rounded,
      isSelected: true,
    );
  }

  /// Generates a sleek, modern minimalist map pin.
  static Future<BitmapDescriptor> _generateMinimalistPin({
    required Color pinColor,
    required IconData iconData,
    bool isSelected = false,
  }) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas = ui.Canvas(pictureRecorder);

    final double width = isSelected ? 104.0 : 88.0;
    final double height = isSelected ? 124.0 : 104.0;

    final double centerX = width / 2;
    final double topY = 8.0;
    final double pinRadius = isSelected ? 34.0 : 28.0;
    final double tipY = height - 10.0;

    final Offset circleCenter = Offset(centerX, topY + pinRadius);

    // 1. Teardrop Pin Path
    final pinPath = ui.Path();
    pinPath.addArc(
      Rect.fromCircle(center: circleCenter, radius: pinRadius),
      0.65,
      4.98,
    );
    pinPath.lineTo(centerX, tipY);
    pinPath.close();

    // 2. Soft Realistic Drop Shadow
    canvas.drawShadow(pinPath, Colors.black.withValues(alpha: 0.45), 5.0, true);

    // 3. Pin Body Fill
    final pinPaint = ui.Paint()
      ..color = pinColor
      ..style = ui.PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(pinPath, pinPaint);

    // 4. Crisp White Outer Border
    final borderPaint = ui.Paint()
      ..color = Colors.white
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3.8 : 3.0
      ..isAntiAlias = true;
    canvas.drawPath(pinPath, borderPaint);

    // 5. White Inner Circle Badge
    final double innerRadius = pinRadius * 0.58;
    final innerCirclePaint = ui.Paint()
      ..color = Colors.white
      ..style = ui.PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(circleCenter, innerRadius, innerCirclePaint);

    // 6. Vector Icon inside White Badge
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(iconData.codePoint),
      style: TextStyle(
        fontSize: innerRadius * 1.25,
        fontFamily: iconData.fontFamily,
        package: iconData.fontPackage,
        color: pinColor,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      circleCenter - Offset(textPainter.width / 2, textPainter.height / 2),
    );

    // Convert to Image
    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    if (bytes == null) return BitmapDescriptor.defaultMarker;
    return BitmapDescriptor.fromBytes(bytes.buffer.asUint8List());
  }

  /// Generates or retrieves a cached cluster icon.
  static Future<BitmapDescriptor> getClusterIcon(int count) async {
    if (_clusterCache.containsKey(count)) {
      return _clusterCache[count]!;
    }
    final descriptor = await _generateClusterIcon(count);
    _clusterCache[count] = descriptor;
    return descriptor;
  }

  static Future<BitmapDescriptor> _generateClusterIcon(int count) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas = ui.Canvas(pictureRecorder);

    const double size = 88.0;
    const double center = size / 2;
    const double radius = 30.0;

    final path = ui.Path()
      ..addOval(Rect.fromCircle(center: const Offset(center, center), radius: radius));

    // Shadow
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.4), 5.0, true);

    // Dark Slate Background
    final bgPaint = ui.Paint()
      ..color = const Color(0xFF1E293B)
      ..style = ui.PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(const Offset(center, center), radius, bgPaint);

    // Crisp White Ring
    final ringPaint = ui.Paint()
      ..color = Colors.white
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..isAntiAlias = true;
    canvas.drawCircle(const Offset(center, center), radius, ringPaint);

    // Counter Text
    final textPainter = TextPainter(
      text: TextSpan(
        text: count > 99 ? '99+' : count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center - textPainter.width / 2, center - textPainter.height / 2),
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    if (bytes == null) return BitmapDescriptor.defaultMarker;
    return BitmapDescriptor.fromBytes(bytes.buffer.asUint8List());
  }
}
