import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/map_interaction_service.dart';
import '../providers/discover_providers.dart';

class FloatingButtons extends ConsumerWidget {
  const FloatingButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationState = ref.watch(currentLocationNotifierProvider);
    final isMarkerSelected = ref.watch(selectedMarkerNotifierProvider) != null;

    // Shift floating buttons upwards when bottom sheet is visible
    final double bottomOffset = isMarkerSelected
        ? (MediaQuery.of(context).size.height * 0.45) + 20.0
        : 100.0; // Avoid overlapping bottom nav bar

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      bottom: bottomOffset,
      right: 18.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Refresh / Recenter viewport markers button (Apple Glass style)
          _AppleGlassMapButton(
            onPressed: () {
              ref.read(markerNotifierProvider.notifier).fetchRemoteMarkersForCurrentViewport();
            },
            icon: Icons.refresh_rounded,
            color: AppPalette.darkAccent,
          ),
          const SizedBox(height: 12),

          // Current GPS Location Button (Apple Glass style)
          _AppleGlassMapButton(
            onPressed: () async {
              if (locationState.permissionGranted && locationState.position != null) {
                final pos = locationState.position!;
                await MapInteractionService.instance.animateTo(
                  pos.latitude,
                  pos.longitude,
                  zoom: 15.0,
                );
              } else {
                await ref.read(currentLocationNotifierProvider.notifier).requestPermission();
              }
            },
            icon: locationState.permissionGranted
                ? Icons.near_me_rounded
                : Icons.location_disabled_rounded,
            color: AppPalette.primary,
            isLoading: locationState.isLoading,
          ),
        ],
      ),
    );
  }
}

class _AppleGlassMapButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;
  final bool isLoading;

  const _AppleGlassMapButton({
    required this.onPressed,
    required this.icon,
    required this.color,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: AppPalette.shadowDeep,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppPalette.white.withValues(alpha: 0.82),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppPalette.white.withValues(alpha: 0.7),
                width: 1.5,
              ),
            ),
            child: IconButton(
              onPressed: onPressed,
              icon: isLoading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: color, strokeWidth: 2),
                    )
                  : Icon(icon, color: color, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}
