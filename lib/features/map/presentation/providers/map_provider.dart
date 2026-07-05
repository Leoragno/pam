import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/config/providers.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../places/domain/models/place.dart';
import '../../../places/domain/models/place_category.dart';
import '../../domain/models/map_viewport.dart';

class MapState {
  const MapState({
    this.places = const [],
    this.isLoading = false,
    this.error,
    this.fromCache = false,
    this.selectedPlace,
    this.categoryFilter,
    this.userPosition,
    this.viewport,
    this.mapStyle = MapStyle.light,
    this.locationFailure,
    this.isNavigating = false,
  });

  final List<Place> places;
  final bool isLoading;
  final Failure? error;
  final bool fromCache;
  final Place? selectedPlace;
  final PlaceCategory? categoryFilter;
  final Position? userPosition;
  final MapViewport? viewport;
  final MapStyle mapStyle;
  final Failure? locationFailure;

  MapState copyWith({
    List<Place>? places,
    bool? isLoading,
    Failure? error,
    bool? fromCache,
    Place? selectedPlace,
    bool clearSelection = false,
    PlaceCategory? categoryFilter,
    bool clearFilter = false,
    Position? userPosition,
    MapViewport? viewport,
    MapStyle? mapStyle,
    Failure? locationFailure,
    bool clearLocationFailure = false,
    bool? isNavigating,
  }) {
    return MapState(
      places: places ?? this.places,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      fromCache: fromCache ?? this.fromCache,
      selectedPlace: clearSelection ? null : (selectedPlace ?? this.selectedPlace),
      categoryFilter: clearFilter ? null : (categoryFilter ?? this.categoryFilter),
      userPosition: userPosition ?? this.userPosition,
      viewport: viewport ?? this.viewport,
      mapStyle: mapStyle ?? this.mapStyle,
      locationFailure: clearLocationFailure ? null : (locationFailure ?? this.locationFailure),
      isNavigating: isNavigating ?? this.isNavigating,
    );
  }
}

class MapNotifier extends StateNotifier<MapState> {
  MapNotifier(this._ref) : super(const MapState());

  final Ref _ref;
  Timer? _debounceTimer;

  Future<void> initLocation() async {
    final locationService = _ref.read(locationServiceProvider);
    try {
      final position = await locationService.getCurrentPosition();
      state = state.copyWith(userPosition: position, clearLocationFailure: true);
    } on Failure catch (e) {
      state = state.copyWith(locationFailure: e);
    } catch (e) {
      state = state.copyWith(
        locationFailure: Failure(message: e.toString()),
      );
    }
  }

  void onViewportChanged(MapViewport viewport) {
    state = state.copyWith(viewport: viewport);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      Duration(milliseconds: AppConfig.instance.mapDebounceMs),
      () => _loadPlaces(viewport),
    );
  }

  Future<void> _loadPlaces(MapViewport viewport) async {
    state = state.copyWith(isLoading: true, error: null);
    final repo = _ref.read(placesRepositoryProvider);
    final userLoc = state.userPosition != null
        ? LatLng(state.userPosition!.latitude, state.userPosition!.longitude)
        : null;

    try {
      final places = await repo.getPlacesInViewport(
        south: viewport.southWest.latitude,
        west: viewport.southWest.longitude,
        north: viewport.northEast.latitude,
        east: viewport.northEast.longitude,
        zoom: viewport.zoom,
        categoryFilter: state.categoryFilter,
        userLocation: userLoc,
      );
      state = state.copyWith(places: places, isLoading: false, fromCache: false);
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, error: e, fromCache: state.places.isNotEmpty);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: Failure(message: e.toString()),
      );
    }
  }

  void setCategoryFilter(PlaceCategory? category) {
    state = state.copyWith(
      categoryFilter: category,
      clearFilter: category == null,
    );
    final viewport = state.viewport;
    if (viewport != null) _loadPlaces(viewport);
  }

  void selectPlace(Place? place) {
    state = state.copyWith(
      selectedPlace: place,
      clearSelection: place == null,
    );
  }

  void toggleMapStyle() {
    state = state.copyWith(
      mapStyle: state.mapStyle == MapStyle.light ? MapStyle.dark : MapStyle.light,
    );
  }

  void setNavigating(bool value) {
    state = state.copyWith(isNavigating: value);
  }

  Future<void> goToMyLocation() async {
    await initLocation();
    final pos = state.userPosition;
    if (pos != null) {
      state = state.copyWith(
        viewport: MapViewport(
          southWest: LatLng(pos.latitude - 0.01, pos.longitude - 0.01),
          northEast: LatLng(pos.latitude + 0.01, pos.longitude + 0.01),
          zoom: AppConstants.defaultZoom,
          center: LatLng(pos.latitude, pos.longitude),
        ),
      );
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _ref.read(placesRepositoryProvider).cancelPendingRequests();
    super.dispose();
  }
}

final mapProvider = StateNotifierProvider<MapNotifier, MapState>(
  (ref) => MapNotifier(ref),
);
