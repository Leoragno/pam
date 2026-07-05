import 'package:latlong2/latlong.dart';
import '../../../../core/config/app_config.dart';
import '../../../../services/cache_store.dart';
import '../../../places/data/mappers/place_mapper.dart';
import '../../../places/domain/models/place.dart';
import '../../../search/data/datasources/nominatim_remote_datasource.dart';
import '../../domain/models/search_result.dart';
import '../../domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl({
    required NominatimRemoteDataSource remoteDataSource,
    CacheStore? cacheService,
  })  : _remote = remoteDataSource,
        _cache = cacheService;

  final NominatimRemoteDataSource _remote;
  final CacheStore? _cache;

  @override
  Future<List<SearchResult>> search(
    String query, {
    LatLng? userLocation,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return [];

    final cacheKey = 'search_${trimmed.toLowerCase()}';
    if (_cache != null) {
      final cached = _cache.get<List>(cacheKey);
      if (cached != null) {
        return _mapResults(cached, userLocation);
      }
    }

    final places = await _remote.search(
      trimmed,
      lat: userLocation?.latitude,
      lon: userLocation?.longitude,
    );

    if (_cache != null) {
      final ttl = Duration(minutes: AppConfig.instance.searchCacheTtlMinutes);
      await _cache.set(
        cacheKey,
        places.map((p) => p.toJson()).toList(),
        ttl: ttl,
      );
    }

    return _mapToResults(places, userLocation);
  }

  List<SearchResult> _mapResults(List raw, LatLng? userLocation) {
    final places = raw
        .map((e) => Place.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return _mapToResults(places, userLocation);
  }

  List<SearchResult> _mapToResults(List<Place> places, LatLng? userLocation) {
    final withDist = PlaceMapper.withDistances(places, userLocation);
    return withDist.map<SearchResult>((Place place) {
      final type = place.source == 'nominatim'
          ? (place.name.contains(',') ? SearchResultType.address : SearchResultType.place)
          : SearchResultType.place;
      return SearchResult(
        id: place.id,
        title: place.name,
        subtitle: place.displayAddress,
        type: type,
        place: place,
      );
    }).toList();
  }
}
