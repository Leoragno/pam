import 'package:latlong2/latlong.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../services/cache_store.dart';
import '../../domain/models/place.dart';
import '../../domain/models/place_category.dart';
import '../../domain/repositories/places_repository.dart';
import '../datasources/overpass_remote_datasource.dart';
import '../mappers/place_mapper.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl({
    required OverpassRemoteDataSource remoteDataSource,
    CacheStore? cacheService,
  })  : _remote = remoteDataSource,
        _cache = cacheService;

  final OverpassRemoteDataSource _remote;
  final CacheStore? _cache;
  final Map<String, DateTime> _lastFetch = {};

  @override
  Future<List<Place>> getPlacesInViewport({
    required double south,
    required double west,
    required double north,
    required double east,
    double zoom = 14,
    PlaceCategory? categoryFilter,
    LatLng? userLocation,
  }) async {
    final cacheKey = 'poi_${south.toStringAsFixed(3)}_${west.toStringAsFixed(3)}_'
        '${north.toStringAsFixed(3)}_${east.toStringAsFixed(3)}_${zoom.toStringAsFixed(1)}_'
        '${categoryFilter?.id ?? 'all'}';

    final last = _lastFetch[cacheKey];
    if (last != null && DateTime.now().difference(last) < AppConstants.requestCooldown) {
      final cached = _readCache(cacheKey);
      if (cached != null) return cached;
    }

    final cached = _readCache(cacheKey);
    if (cached != null) {
      _refreshInBackground(south, west, north, east, zoom, cacheKey, categoryFilter, userLocation);
      return _process(cached, categoryFilter, userLocation);
    }

    try {
      final places = await _remote.fetchPlacesInBbox(
        south: south,
        west: west,
        north: north,
        east: east,
        zoom: zoom,
      );
      await _writeCache(cacheKey, places);
      _lastFetch[cacheKey] = DateTime.now();
      return _process(places, categoryFilter, userLocation);
    } catch (e) {
      if (cached != null) return _process(cached, categoryFilter, userLocation);
      if (e is Failure) rethrow;
      throw Failure(message: e.toString());
    }
  }

  List<Place>? _readCache(String key) {
    if (_cache == null) return null;
    final raw = _cache.get<List>(key);
    if (raw == null) return null;
    return raw
        .map((e) => Place.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _writeCache(String key, List<Place> places) async {
    if (_cache == null) return;
    final ttl = Duration(minutes: AppConfig.instance.poiCacheTtlMinutes);
    await _cache.set(
      key,
      places.map((p) => p.toJson()).toList(),
      ttl: ttl,
    );
  }

  void _refreshInBackground(
    double south,
    double west,
    double north,
    double east,
    double zoom,
    String cacheKey,
    PlaceCategory? categoryFilter,
    LatLng? userLocation,
  ) {
    _remote.fetchPlacesInBbox(
      south: south,
      west: west,
      north: north,
      east: east,
      zoom: zoom,
    ).then((places) async {
      await _writeCache(cacheKey, places);
      _lastFetch[cacheKey] = DateTime.now();
    }).catchError((_) {});
  }

  List<Place> _process(
    List<Place> places,
    PlaceCategory? categoryFilter,
    LatLng? userLocation,
  ) {
    final withDist = PlaceMapper.withDistances(places, userLocation);
    return PlaceMapper.sortAndLimit(
      withDist,
      filter: categoryFilter,
      limit: AppConstants.maxPoisPerRequest,
    );
  }

  @override
  void cancelPendingRequests() => _remote.cancelPending();
}
