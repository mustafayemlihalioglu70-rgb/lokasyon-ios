import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../data/datasources/discover_remote_data_source.dart';
import '../../data/datasources/discover_local_data_source.dart';
import '../../data/repositories_impl/discover_repository_impl.dart';
import '../../domain/entities/discover_marker.dart';
import '../../domain/repositories/discover_repository.dart';

part 'discover_providers.g.dart';

class LocationState {
  final Position? position;
  final bool serviceEnabled;
  final bool permissionGranted;
  final bool permissionDenied;
  final bool permissionPermanentlyDenied;
  final bool isAccurate;
  final bool isLoading;
  final String? errorMessage;

  const LocationState({
    this.position,
    required this.serviceEnabled,
    required this.permissionGranted,
    required this.permissionDenied,
    required this.permissionPermanentlyDenied,
    required this.isAccurate,
    required this.isLoading,
    this.errorMessage,
  });

  LocationState copyWith({
    Position? position,
    bool? serviceEnabled,
    bool? permissionGranted,
    bool? permissionDenied,
    bool? permissionPermanentlyDenied,
    bool? isAccurate,
    bool? isLoading,
    String? errorMessage,
  }) {
    return LocationState(
      position: position ?? this.position,
      serviceEnabled: serviceEnabled ?? this.serviceEnabled,
      permissionGranted: permissionGranted ?? this.permissionGranted,
      permissionDenied: permissionDenied ?? this.permissionDenied,
      permissionPermanentlyDenied: permissionPermanentlyDenied ?? this.permissionPermanentlyDenied,
      isAccurate: isAccurate ?? this.isAccurate,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class MapViewportState {
  final double centerLat;
  final double centerLng;
  final double latDelta;
  final double lngDelta;
  final double zoom;
  final bool isIdle;

  const MapViewportState({
    required this.centerLat,
    required this.centerLng,
    required this.latDelta,
    required this.lngDelta,
    required this.zoom,
    required this.isIdle,
  });

  MapViewportState copyWith({
    double? centerLat,
    double? centerLng,
    double? latDelta,
    double? lngDelta,
    double? zoom,
    bool? isIdle,
  }) {
    return MapViewportState(
      centerLat: centerLat ?? this.centerLat,
      centerLng: centerLng ?? this.centerLng,
      latDelta: latDelta ?? this.latDelta,
      lngDelta: lngDelta ?? this.lngDelta,
      zoom: zoom ?? this.zoom,
      isIdle: isIdle ?? this.isIdle,
    );
  }
}

@riverpod
class CurrentLocationNotifier extends _$CurrentLocationNotifier {
  StreamSubscription<Position>? _positionSubscription;

  @override
  LocationState build() {
    ref.onDispose(() {
      _positionSubscription?.cancel();
    });
    
    _init();
    return const LocationState(
      serviceEnabled: true,
      permissionGranted: false,
      permissionDenied: false,
      permissionPermanentlyDenied: false,
      isAccurate: true,
      isLoading: true,
    );
  }

  Future<void> _init() async {
    try {
      final enabled = await LocationService.isLocationServiceEnabled();
      if (!enabled) {
        state = state.copyWith(serviceEnabled: false, isLoading: false, errorMessage: 'GPS servisi kapalı.');
        return;
      }

      final permission = await Permission.locationWhenInUse.status;
      if (permission.isGranted) {
        await _startTracking();
      } else if (permission.isPermanentlyDenied) {
        state = state.copyWith(
          permissionPermanentlyDenied: true,
          permissionGranted: false,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          permissionDenied: true,
          permissionGranted: false,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> requestPermission() async {
    state = state.copyWith(isLoading: true);
    final granted = await PermissionService.requestLocationPermission();
    if (granted) {
      await _startTracking();
    } else {
      final status = await Permission.locationWhenInUse.status;
      state = state.copyWith(
        permissionGranted: false,
        permissionDenied: !status.isPermanentlyDenied,
        permissionPermanentlyDenied: status.isPermanentlyDenied,
        isLoading: false,
      );
    }
  }

  Future<void> _startTracking() async {
    try {
      final pos = await LocationService.getCurrentPosition();
      if (pos != null) {
        final accurate = LocationService.verifyGPSAccuracy(pos);
        state = state.copyWith(
          position: pos,
          permissionGranted: true,
          permissionDenied: false,
          permissionPermanentlyDenied: false,
          isAccurate: accurate,
          isLoading: false,
        );

        // Listen for changes
        await _positionSubscription?.cancel();
        _positionSubscription = LocationService.getPositionStream().listen((newPos) {
          final isAcc = LocationService.verifyGPSAccuracy(newPos);
          state = state.copyWith(
            position: newPos,
            isAccurate: isAcc,
          );
        });
      } else {
        state = state.copyWith(isLoading: false, errorMessage: 'Mevcut konum alınamadı.');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

@riverpod
class DiscoverMapNotifier extends _$DiscoverMapNotifier {
  Timer? _debounceTimer;

  @override
  MapViewportState build() {
    // Default Istanbul coordinates
    return const MapViewportState(
      centerLat: 41.0082,
      centerLng: 28.9784,
      latDelta: 0.02,
      lngDelta: 0.02,
      zoom: 14.0,
      isIdle: true,
    );
  }

  void updateViewport({
    required double centerLat,
    required double centerLng,
    required double latDelta,
    required double lngDelta,
    required double zoom,
  }) {
    state = state.copyWith(
      centerLat: centerLat,
      centerLng: centerLng,
      latDelta: latDelta,
      lngDelta: lngDelta,
      zoom: zoom,
      isIdle: false,
    );
    _debounceTimer?.cancel();
  }

  void setCameraIdle() {
    state = state.copyWith(isIdle: true);
    _debounceTimer?.cancel();
    // Debounce Firestore queries after camera becomes idle by 400 ms
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      ref.read(markerNotifierProvider.notifier).fetchRemoteMarkersForCurrentViewport();
    });
  }
}

@riverpod
class FilterNotifier extends _$FilterNotifier {
  @override
  List<String> build() {
    return ['memories', 'events', 'businesses'];
  }

  void toggleFilter(String filter) {
    if (state.contains(filter)) {
      state = state.where((f) => f != filter).toList();
    } else {
      state = [...state, filter];
    }
    // Refresh markers based on new filter selection
    ref.read(discoverMapNotifierProvider.notifier).setCameraIdle();
  }

  void clearFilters() {
    state = [];
    ref.read(discoverMapNotifierProvider.notifier).setCameraIdle();
  }
}

@riverpod
class SearchNotifier extends _$SearchNotifier {
  @override
  String build() {
    return '';
  }

  void setQuery(String q) {
    state = q;
  }
}

@riverpod
class SelectedMarkerNotifier extends _$SelectedMarkerNotifier {
  @override
  DiscoverMarker? build() {
    return null;
  }

  void select(DiscoverMarker? marker) {
    state = marker;
  }
}

@riverpod
class MarkerNotifier extends _$MarkerNotifier {
  late final DiscoverRepository _repository;

  @override
  FutureOr<List<DiscoverMarker>> build() {
    _repository = DiscoverRepositoryImpl(
      remoteDataSource: DiscoverRemoteDataSourceImpl(),
      localDataSource: DiscoverLocalDataSourceImpl(),
    );
    return _fetchLocalMarkers();
  }

  Future<List<DiscoverMarker>> _fetchLocalMarkers() async {
    final viewport = ref.watch(discoverMapNotifierProvider);
    final filters = ref.watch(filterNotifierProvider);

    final minLat = viewport.centerLat - (viewport.latDelta / 2);
    final maxLat = viewport.centerLat + (viewport.latDelta / 2);
    final minLng = viewport.centerLng - (viewport.lngDelta / 2);
    final maxLng = viewport.centerLng + (viewport.lngDelta / 2);

    final res = await _repository.getVisibleMarkers(
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
      zoom: viewport.zoom,
      filters: filters,
    );

    return res.fold(
      onSuccess: (data) => data,
      onFailure: (_) => [],
    );
  }

  Future<void> fetchRemoteMarkersForCurrentViewport() async {
    final viewport = ref.read(discoverMapNotifierProvider);
    final filters = ref.read(filterNotifierProvider);

    final minLat = viewport.centerLat - (viewport.latDelta / 2);
    final maxLat = viewport.centerLat + (viewport.latDelta / 2);
    final minLng = viewport.centerLng - (viewport.lngDelta / 2);
    final maxLng = viewport.centerLng + (viewport.lngDelta / 2);

    // Prefetch surrounding geohashes asynchronously
    unawaited(_repository.prefetchVisibleTiles(
      centerLat: viewport.centerLat,
      centerLng: viewport.centerLng,
      latDelta: viewport.latDelta,
      lngDelta: viewport.lngDelta,
      zoom: viewport.zoom,
    ));

    final repositoryImpl = _repository as DiscoverRepositoryImpl;
    final res = await repositoryImpl.refreshViewport(
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
      zoom: viewport.zoom,
      filters: filters,
    );

    await res.fold(
      onSuccess: (data) async {
        if (data.isNotEmpty) {
          state = AsyncValue.data(data);
        } else {
          final cached = await _fetchLocalMarkers();
          state = AsyncValue.data(cached);
        }
      },
      onFailure: (err) async {
        LoggerService.w('Remote marker fetch failed: ${err.message}');
        final cached = await _fetchLocalMarkers();
        state = AsyncValue.data(cached);
      },
    );
  }
}

@riverpod
Future<List<DiscoverMarker>> searchResults(SearchResultsRef ref) async {
  final query = ref.watch(searchNotifierProvider);
  if (query.trim().isEmpty) return [];

  final repository = DiscoverRepositoryImpl(
    remoteDataSource: DiscoverRemoteDataSourceImpl(),
    localDataSource: DiscoverLocalDataSourceImpl(),
  );

  final res = await repository.search(query);
  return res.fold(
    onSuccess: (data) => data,
    onFailure: (_) => [],
  );
}
