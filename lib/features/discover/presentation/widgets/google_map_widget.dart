import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/map_interaction_service.dart';
import '../../../../core/services/logger_service.dart';
import '../providers/discover_providers.dart';
import '../utils/cluster_manager.dart';
import '../utils/marker_icon_generator.dart';
import '../../domain/entities/discover_marker.dart';

class GoogleMapWidget extends ConsumerStatefulWidget {
  const GoogleMapWidget({super.key});

  @override
  ConsumerState<GoogleMapWidget> createState() => _GoogleMapWidgetState();
}

class _GoogleMapWidgetState extends ConsumerState<GoogleMapWidget> {
  GoogleMapController? _mapController;
  Set<Marker> _mapMarkers = {};
  double _currentZoom = 14.0;
  final PixelClusterManager _clusterManager = PixelClusterManager(clusterRadiusPixels: 72.0);

  List<DiscoverMarker>? _lastRawMarkers;
  DiscoverMarker? _lastSelectedMarker;
  double? _lastZoom;

  @override
  void dispose() {
    MapInteractionService.instance.clearController();
    super.dispose();
  }

  Future<void> _onMapCreated(GoogleMapController controller) async {
    _mapController = controller;
    MapInteractionService.instance.setController(controller);
    
    // Warm up the SVG cache
    await MarkerIconGenerator.init();

    // Trigger initial viewport bounds fetch & marker load
    await _updateViewportBounds();
    unawaited(ref.read(markerNotifierProvider.notifier).fetchRemoteMarkersForCurrentViewport());
  }

  Future<void> _updateViewportBounds() async {
    final controller = _mapController;
    if (controller == null) return;

    try {
      final LatLngBounds bounds = await controller.getVisibleRegion();
      final double centerLat = (bounds.northeast.latitude + bounds.southwest.latitude) / 2;
      final double centerLng = (bounds.northeast.longitude + bounds.southwest.longitude) / 2;
      final double latDelta = (bounds.northeast.latitude - bounds.southwest.latitude).abs();
      final double lngDelta = (bounds.northeast.longitude - bounds.southwest.longitude).abs();

      final zoom = await controller.getZoomLevel();
      _currentZoom = zoom;

      ref.read(discoverMapNotifierProvider.notifier).updateViewport(
        centerLat: centerLat,
        centerLng: centerLng,
        latDelta: latDelta.clamp(0.001, 180.0),
        lngDelta: lngDelta.clamp(0.001, 360.0),
        zoom: zoom,
      );
    } catch (e, stack) {
      LoggerService.e('Failed to fetch visible map region', e, stack);
    }
  }

  void _onCameraIdle() {
    _updateViewportBounds().then((_) {
      ref.read(discoverMapNotifierProvider.notifier).setCameraIdle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(currentLocationNotifierProvider);
    final markersAsync = ref.watch(markerNotifierProvider);
    final selectedMarker = ref.watch(selectedMarkerNotifierProvider);

    // Trigger recalculation when the selected marker changes (e.g. tapped from feed)
    // markersAsync.when only fires when marker data changes; this listener
    // covers the case where only the selection changes.
    ref.listen<DiscoverMarker?>(selectedMarkerNotifierProvider, (previous, next) {
      if (previous != next) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            final rawMarkers = ref.read(markerNotifierProvider).valueOrNull ?? [];
            _recalculateClusteredMarkers(rawMarkers, next);
          }
        });
      }
    });

    final LatLng initialPosition = locationState.position != null
        ? LatLng(locationState.position!.latitude, locationState.position!.longitude)
        : const LatLng(41.0082, 28.9784); // Istanbul fallback

    markersAsync.when(
      data: (markerList) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _recalculateClusteredMarkers(markerList, selectedMarker);
          }
        });
      },
      loading: () {},
      error: (err, stack) {},
    );

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: initialPosition,
        zoom: _currentZoom,
      ),
      onMapCreated: _onMapCreated,
      onCameraMove: (position) {
        _currentZoom = position.zoom;
      },
      onCameraIdle: _onCameraIdle,
      markers: _mapMarkers,
      myLocationEnabled: locationState.permissionGranted,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      onLongPress: (LatLng point) {
        showModalBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          backgroundColor: AppPalette.white,
          elevation: 16,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (context) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppPalette.secondaryText.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppPalette.primary.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_photo_alternate_rounded, color: AppPalette.primary, size: 24),
                      ),
                      title: const Text('Anı Ekle', style: TextStyle(fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                      subtitle: const Text('Seçilen koordinata yeni bir anı ekle', style: TextStyle(color: AppPalette.secondaryText, fontSize: 12.5)),
                      onTap: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        context.push('/create-memory?lat=${point.latitude}&lng=${point.longitude}');
                      },
                    ),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppPalette.warmAccent.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.event_rounded, color: AppPalette.warmAccent, size: 24),
                      ),
                      title: const Text('Etkinlik Ekle', style: TextStyle(fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                      subtitle: const Text('Seçilen koordinata yeni bir etkinlik düzenle', style: TextStyle(color: AppPalette.secondaryText, fontSize: 12.5)),
                      onTap: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        context.push('/create-event?lat=${point.latitude}&lng=${point.longitude}');
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _recalculateClusteredMarkers(List<DiscoverMarker> rawMarkers, DiscoverMarker? selectedMarker) async {
    if (_lastRawMarkers == rawMarkers && 
        _lastSelectedMarker == selectedMarker && 
        _lastZoom == _currentZoom) {
      return;
    }
    _lastRawMarkers = rawMarkers;
    _lastSelectedMarker = selectedMarker;
    _lastZoom = _currentZoom;

    // 1. Compute clusters on background/UI thread
    final startTime = DateTime.now();
    final clusters = _clusterManager.cluster(
      markers: rawMarkers,
      zoom: _currentZoom,
    );
    final calcTime = DateTime.now().difference(startTime).inMicroseconds;
    LoggerService.d('Cluster calculation took: ${calcTime / 1000} ms for ${rawMarkers.length} markers.');

    final Set<Marker> newMarkers = {};

    for (final cluster in clusters) {
      if (cluster.markers.length == 1) {
        // Individual Pin
        final marker = cluster.markers.first;
        final isSelected = selectedMarker != null && selectedMarker.id == marker.id;
        final icon = MarkerIconGenerator.getIcon(
          isSelected 
              ? 'selected' 
              : (marker.isSponsored 
                  ? 'sponsored' 
                  : (marker.type == DiscoverMarkerType.business ? 'prominentBusiness' : marker.type.name))
        );

        newMarkers.add(
          Marker(
            markerId: MarkerId('pin_${marker.id}'),
            position: LatLng(marker.latitude, marker.longitude),
            icon: icon,
            onTap: () {
              ref.read(selectedMarkerNotifierProvider.notifier).select(marker);
            },
          ),
        );
      } else {
        // Cluster Pin
        final count = cluster.markers.length;
        final LatLng centerPos = cluster.centerLatLng;
        final clusterIcon = await MarkerIconGenerator.getClusterIcon(count);

        newMarkers.add(
          Marker(
            markerId: MarkerId('cluster_${centerPos.latitude}_${centerPos.longitude}_$count'),
            position: centerPos,
            icon: clusterIcon,
            onTap: () {
              // Zoom camera in to cluster bounds
              _zoomInToCluster(cluster);
            },
          ),
        );
      }
    }

    // Explicitly add selectedMarker if not already present in the computed set
    if (selectedMarker != null) {
      final bool alreadyDrawn = newMarkers.any((m) => m.markerId == MarkerId('pin_${selectedMarker.id}'));
      if (!alreadyDrawn) {
        final icon = MarkerIconGenerator.getIcon('selected');
        newMarkers.add(
          Marker(
            markerId: MarkerId('pin_${selectedMarker.id}'),
            position: LatLng(selectedMarker.latitude, selectedMarker.longitude),
            icon: icon,
            onTap: () {
              ref.read(selectedMarkerNotifierProvider.notifier).select(selectedMarker);
            },
          ),
        );
      }
    }

    // 2. Perform set diffing to only update changed items
    final Map<MarkerId, Marker> currentMap = {for (final m in _mapMarkers) m.markerId: m};
    final Map<MarkerId, Marker> newMap = {for (final m in newMarkers) m.markerId: m};

    final Set<Marker> diffedSet = {};

    newMap.forEach((id, newM) {
      final currentM = currentMap[id];
      if (currentM != null && currentM.position == newM.position && currentM.icon == newM.icon) {
        diffedSet.add(currentM); // Reuse identical object reference
      } else {
        diffedSet.add(newM); // Add new or modified marker
      }
    });

    if (mounted) {
      setState(() {
        _mapMarkers = diffedSet;
      });
    }
  }

  void _zoomInToCluster(MapCluster cluster) {
    if (_mapController == null) return;
    
    // Zoom in by 2 levels on double tap cluster, centered on average position
    final LatLng center = cluster.centerLatLng;
    final double targetZoom = min(_currentZoom + 2.0, 18.0);
    
    MapInteractionService.instance.animateTo(
      center.latitude,
      center.longitude,
      zoom: targetZoom,
    );
  }
}
