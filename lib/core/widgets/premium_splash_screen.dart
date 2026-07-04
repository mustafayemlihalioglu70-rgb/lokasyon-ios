import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'lokasyon_logo.dart';
import 'organic_map_lines.dart';

/// Premium Apple HIG-inspired Splash Screen for Lokasyon.
///
/// Features:
/// - Warm Ivory (#FFF8F0) background
/// - Staggered 2.5-second animation sequence
/// - 60 FPS vector logo scale, fade & blur reduction
/// - Animated organic topographic map lines depth (4% opacity)
/// - Spring compass needle rotation (5 degrees once)
/// - Smooth upward translation (-40px) & seamless app fade-in
class PremiumSplashScreen extends StatefulWidget {
  final Widget child;

  const PremiumSplashScreen({
    super.key,
    required this.child,
  });

  @override
  State<PremiumSplashScreen> createState() => _PremiumSplashScreenState();
}

class _PremiumSplashScreenState extends State<PremiumSplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // Animation Intervals (Total 2500ms)
  // Step 2: 200ms - 800ms (Interval 0.08 - 0.32)
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoBlur;

  // Step 4: 1200ms - 1600ms (Interval 0.48 - 0.64)
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  // Step 5: 1400ms - 1800ms (Interval 0.56 - 0.72)
  late final Animation<double> _sloganOpacity;
  late final Animation<Offset> _sloganSlide;

  // Step 7: 1500ms - 2000ms (Interval 0.60 - 0.80)
  late final Animation<double> _compassRotation;

  // Step 8: 2100ms - 2500ms (Interval 0.84 - 1.00)
  late final Animation<double> _splashUpwardShift;
  late final Animation<double> _appOpacity;
  late final Animation<double> _splashOverlayOpacity;

  bool _isSplashComplete = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Step 2: Logo scale (60% to 100%), opacity & blur removal
    _logoScale = Tween<double>(begin: 0.60, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.32, curve: Curves.easeOutCubic),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.32, curve: Curves.easeOut),
      ),
    );
    _logoBlur = Tween<double>(begin: 12.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.32, curve: Curves.easeOut),
      ),
    );

    // Step 4: "LOKASYON" text fade in
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.48, 0.64, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.48, 0.64, curve: Curves.easeOutCubic),
      ),
    );

    // Step 5: Slogan fade in
    _sloganOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.56, 0.72, curve: Curves.easeOut),
      ),
    );
    _sloganSlide = Tween<Offset>(
      begin: const Offset(0, 0.20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.56, 0.72, curve: Curves.easeOutCubic),
      ),
    );

    // Step 7: Compass needle 5-degree spring rotation (5 * pi / 180 = ~0.087 rad)
    _compassRotation = Tween<double>(begin: 0.0, end: 5.0 * (math.pi / 180)).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.60, 0.80, curve: Curves.elasticOut),
      ),
    );

    // Step 8 & 9: Move upward 40px while app fades in
    _splashUpwardShift = Tween<double>(begin: 0.0, end: -40.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.84, 1.00, curve: Curves.easeInOutCubic),
      ),
    );
    _appOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.84, 1.00, curve: Curves.easeIn),
      ),
    );
    _splashOverlayOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.88, 1.00, curve: Curves.easeOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            _isSplashComplete = true;
          });
        }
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
    if (_isSplashComplete) {
      return widget.child;
    }

    return Stack(
      children: [
        // 1. Underlaid Application Widget
        AnimatedBuilder(
          animation: _appOpacity,
          builder: (context, child) {
            return Opacity(
              opacity: _appOpacity.value,
              child: widget.child,
            );
          },
        ),

        // 2. Premium Apple HIG Splash Screen Overlay
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (_splashOverlayOpacity.value <= 0.001) {
              return const SizedBox.shrink();
            }

            final blurValue = _logoBlur.value;

            return Opacity(
              opacity: _splashOverlayOpacity.value.clamp(0.0, 1.0),
              child: Scaffold(
                backgroundColor: const Color(0xFFFFF8F0), // Warm Ivory
                body: Stack(
                  children: [
                    // Step 6: Organic Map Lines (4% opacity background depth)
                    const OrganicMapLines(
                      lineColor: Color(0xFF2E4A31),
                    ),

                    // Central Splash Content Stack
                    Center(
                      child: Transform.translate(
                        offset: Offset(0, _splashUpwardShift.value),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Step 2 & 7: Logo (Scale, Fade, Blur Removal & Compass Rotation)
                            Opacity(
                              opacity: _logoOpacity.value.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: _logoScale.value,
                                child: blurValue > 0.05
                                    ? ImageFilterWidget(
                                        blur: blurValue,
                                        child: LokasyonLogo(
                                          size: 110.0,
                                          compassAngle: _compassRotation.value,
                                          primaryColor: const Color(0xFF2E4A31),
                                          accentColor: const Color(0xFFD4AF37),
                                          backgroundColor: const Color(0xFFFFF8F0),
                                          heroTag: 'app_logo',
                                        ),
                                      )
                                    : LokasyonLogo(
                                        size: 110.0,
                                        compassAngle: _compassRotation.value,
                                        primaryColor: const Color(0xFF2E4A31),
                                        accentColor: const Color(0xFFD4AF37),
                                        backgroundColor: const Color(0xFFFFF8F0),
                                        heroTag: 'app_logo',
                                      ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Step 4: Text "LOKASYON"
                            SlideTransition(
                              position: _textSlide,
                              child: Opacity(
                                opacity: _textOpacity.value.clamp(0.0, 1.0),
                                child: const Text(
                                  'LOKASYON',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600, // Medium weight
                                    letterSpacing: 5.5, // Increased letter spacing
                                    color: Color(0xFF2E4A31), // #2E4A31
                                    fontFamily: 'Roboto', // Fallback for SF Pro / Geist
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Step 5: Slogan "Şehrini paylaş, şehrini keşfet."
                            SlideTransition(
                              position: _sloganSlide,
                              child: Opacity(
                                opacity: (_sloganOpacity.value * 0.70).clamp(0.0, 0.70), // 70% max opacity
                                child: const Text(
                                  'Şehrini paylaş, şehrini keşfet.',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 0.2,
                                    color: Color(0xFF2E4A31),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Helper widget to apply ImageFilter.blur safely
class ImageFilterWidget extends StatelessWidget {
  final double blur;
  final Widget child;

  const ImageFilterWidget({
    super.key,
    required this.blur,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: child,
    );
  }
}
