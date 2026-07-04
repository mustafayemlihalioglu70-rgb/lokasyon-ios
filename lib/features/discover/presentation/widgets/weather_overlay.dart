import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../living_city/domain/entities/weather_data.dart';
import '../../../living_city/presentation/providers/living_city_providers.dart';

class WeatherOverlay extends ConsumerStatefulWidget {
  const WeatherOverlay({super.key});

  @override
  ConsumerState<WeatherOverlay> createState() => _WeatherOverlayState();
}

class _WeatherOverlayState extends ConsumerState<WeatherOverlay>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final Random _random = Random();
  bool _isVisible = true;
  double _lightningOpacity = 0.0;
  DateTime _lastLightningTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_updateParticles);

    _controller.repeat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_isVisible && !_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    }
  }

  void _updateParticles() {
    if (!mounted || !_isVisible) return;
    
    final weatherState = ref.read(livingCityProvider);
    final condition = weatherState?.weather.condition ?? WeatherCondition.cloudy;

    if (condition == WeatherCondition.rain ||
        condition == WeatherCondition.snow ||
        condition == WeatherCondition.storm) {
      
      // Initialize particles if empty or condition changed
      final int targetCount = condition == WeatherCondition.storm ? 80 : 60;
      if (_particles.length != targetCount) {
        _particles.clear();
        for (int i = 0; i < targetCount; i++) {
          _particles.add(_generateParticle(condition, initial: true));
        }
      }

      // Update positions
      for (final p in _particles) {
        p.y += p.speed;
        p.x += sin(p.angle) * 0.5;

        // Reset if offscreen
        if (p.y > 800) {
          p.y = -20;
          p.x = _random.nextDouble() * 500;
        }
      }
    } else {
      if (_particles.isNotEmpty) {
        _particles.clear();
      }
    }

    // Handle storm lightning flash
    if (condition == WeatherCondition.storm) {
      final now = DateTime.now();
      if (_lightningOpacity > 0.0) {
        _lightningOpacity -= 0.08;
        if (_lightningOpacity < 0.0) _lightningOpacity = 0.0;
      } else if (now.difference(_lastLightningTime).inSeconds > 8 && _random.nextDouble() < 0.01) {
        _lightningOpacity = 0.6;
        _lastLightningTime = now;
      }
    } else {
      _lightningOpacity = 0.0;
    }

    setState(() {});
  }

  _Particle _generateParticle(WeatherCondition condition, {bool initial = false}) {
    final double x = _random.nextDouble() * 500;
    final double y = initial ? _random.nextDouble() * 800 : -20.0;
    
    if (condition == WeatherCondition.snow) {
      return _Particle(
        x: x,
        y: y,
        speed: _random.nextDouble() * 1.5 + 0.8,
        size: _random.nextDouble() * 3.0 + 2.0,
        angle: _random.nextDouble() * 2.0 * pi,
        opacity: _random.nextDouble() * 0.5 + 0.3,
      );
    } else {
      // Rain or Storm
      return _Particle(
        x: x,
        y: y,
        speed: _random.nextDouble() * 8.0 + 12.0,
        size: _random.nextDouble() * 15.0 + 15.0, // length of rain drop
        angle: 85 * pi / 180, // slightly slanted
        opacity: _random.nextDouble() * 0.3 + 0.2,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Respect reduced-motion settings
    final accessibilityDisableAnimation = MediaQuery.of(context).disableAnimations;
    
    final weatherState = ref.watch(livingCityProvider);
    if (weatherState == null) return const SizedBox.shrink();

    final condition = weatherState.weather.condition;

    return VisibilityDetector(
      key: const Key('weather_overlay_visibility'),
      onVisibilityChanged: (info) {
        if (!mounted) return;
        final visible = info.visibleFraction > 0.01;
        if (visible != _isVisible) {
          _isVisible = visible;
          if (_isVisible) {
            if (!accessibilityDisableAnimation) _controller.repeat();
          } else {
            _controller.stop();
          }
        }
      },
      child: TickerMode(
        enabled: _isVisible && !accessibilityDisableAnimation,
        child: IgnorePointer(
          child: Stack(
            children: [
              // Weather particle drawing
              if (!accessibilityDisableAnimation && _particles.isNotEmpty)
                CustomPaint(
                  size: Size.infinite,
                  painter: _WeatherPainter(
                    particles: _particles,
                    condition: condition,
                  ),
                ),
              // Day/Night and Weather Color Filters
              CustomPaint(
                size: Size.infinite,
                painter: _EnvironmentOverlayPainter(
                  condition: condition,
                  timeOfDay: weatherState.timeOfDay,
                  season: weatherState.season,
                  lightningOpacity: _lightningOpacity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Particle {
  double x;
  double y;
  double speed;
  double size;
  double angle;
  double opacity;

  _Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.angle,
    required this.opacity,
  });
}

class _WeatherPainter extends CustomPainter {
  final List<_Particle> particles;
  final WeatherCondition condition;

  _WeatherPainter({
    required this.particles,
    required this.condition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    if (condition == WeatherCondition.snow) {
      for (final p in particles) {
        paint.color = Colors.white.withOpacity(p.opacity);
        // Map relative X to actual screen size
        final double screenX = (p.x / 500) * size.width;
        final double screenY = (p.y / 800) * size.height;
        canvas.drawCircle(Offset(screenX, screenY), p.size, paint);
      }
    } else if (condition == WeatherCondition.rain || condition == WeatherCondition.storm) {
      paint.style = PaintingStyle.stroke;
      paint.strokeCap = StrokeCap.round;
      
      for (final p in particles) {
        paint.color = const Color(0xFFB3E5FC).withOpacity(p.opacity);
        paint.strokeWidth = 1.2;

        final double screenX = (p.x / 500) * size.width;
        final double screenY = (p.y / 800) * size.height;

        final dx = p.size * cos(p.angle);
        final dy = p.size * sin(p.angle);

        canvas.drawLine(
          Offset(screenX, screenY),
          Offset(screenX + dx, screenY + dy),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherPainter oldDelegate) => true;
}

class _EnvironmentOverlayPainter extends CustomPainter {
  final WeatherCondition condition;
  final DayNightCycle timeOfDay;
  final Season season;
  final double lightningOpacity;

  _EnvironmentOverlayPainter({
    required this.condition,
    required this.timeOfDay,
    required this.season,
    required this.lightningOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()..style = PaintingStyle.fill;

    // 1. Appy Season Color Tone Overlay
    Color seasonColor = Colors.transparent;
    switch (season) {
      case Season.spring:
        seasonColor = const Color(0x054CAF50); // Hint of fresh green
        break;
      case Season.summer:
        seasonColor = const Color(0x05FFEB3B); // Warm sun tint
        break;
      case Season.autumn:
        seasonColor = const Color(0x08FF9800); // Orange/brown tint
        break;
      case Season.winter:
        seasonColor = const Color(0x0503A9F4); // Light frosty blue tint
        break;
    }
    paint.color = seasonColor;
    canvas.drawRect(rect, paint);

    // 2. Apply Day/Night Cycle Filter
    Color timeColor = Colors.transparent;
    switch (timeOfDay) {
      case DayNightCycle.morning:
        timeColor = const Color(0x11FF9800); // Warm sunrise glow
        break;
      case DayNightCycle.day:
        timeColor = Colors.transparent;
        break;
      case DayNightCycle.sunset:
        timeColor = const Color(0x1DFF3D00); // Deep red/orange sunset
        break;
      case DayNightCycle.night:
        timeColor = const Color(0x400A0E29); // Dark blue overlay for night
        break;
    }
    paint.color = timeColor;
    canvas.drawRect(rect, paint);

    // 3. Apply Weather Overlays (Sunlight / Fog haze)
    if (condition == WeatherCondition.sunny) {
      // Soft radial sun flare at top right corner
      final center = Offset(size.width * 0.9, size.height * 0.1);
      final radius = min(size.width, size.height) * 0.5;
      final gradient = RadialGradient(
        colors: [
          const Color(0x3BFFF9C4),
          const Color(0x10FFE082),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      );
      paint.shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawRect(rect, paint);
      paint.shader = null;
    } else if (condition == WeatherCondition.fog) {
      // Light overlay for fog
      paint.color = const Color(0x4AE0E0E0);
      canvas.drawRect(rect, paint);
    }

    // 4. Storm Lightning Flash
    if (lightningOpacity > 0.0) {
      paint.color = Colors.white.withOpacity(lightningOpacity);
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EnvironmentOverlayPainter oldDelegate) {
    return oldDelegate.condition != condition ||
        oldDelegate.timeOfDay != timeOfDay ||
        oldDelegate.season != season ||
        oldDelegate.lightningOpacity != lightningOpacity;
  }
}
