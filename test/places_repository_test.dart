import 'package:flutter_test/flutter_test.dart';
import 'package:wayra/core/config/app_config.dart';
import 'package:wayra/features/places/data/datasources/overpass_remote_datasource.dart';
import 'package:wayra/features/places/data/repositories/places_repository_impl.dart';
import 'package:wayra/features/places/domain/models/place.dart';
import 'package:wayra/features/places/domain/models/place_category.dart';
import 'package:wayra/core/network/dio_client.dart';
import 'package:wayra/services/cache_store.dart';

void main() {
  setUpAll(() {
    AppConfig.init({});
  });

  group('PlacesRepositoryImpl cache', () {
    test('returns cached data when remote fails', () async {
      final cache = _MemoryCache();
      final fake = _FakeOverpass([
        Place(
          id: 'node/1',
          name: 'Test',
          latitude: 41.9,
          longitude: 12.5,
          category: PlaceCategory.restaurant,
        ),
      ]);

      final repo = PlacesRepositoryImpl(
        remoteDataSource: fake,
        cacheService: cache,
      );

      final first = await repo.getPlacesInViewport(
        south: 41.85,
        west: 12.45,
        north: 41.95,
        east: 12.55,
      );
      expect(first.length, 1);

      fake.shouldFail = true;
      final second = await repo.getPlacesInViewport(
        south: 41.85,
        west: 12.45,
        north: 41.95,
        east: 12.55,
      );
      expect(second.length, 1);
      expect(second.first.name, 'Test');
    });
  });
}

class _MemoryCache implements CacheStore {
  final _data = <String, Map<String, dynamic>>{};

  @override
  T? get<T>(String key) {
    final entry = _data[key];
    if (entry == null) return null;
    final expiresAt = entry['expires_at'] as String?;
    if (expiresAt != null && DateTime.now().isAfter(DateTime.parse(expiresAt))) {
      _data.remove(key);
      return null;
    }
    return entry['value'] as T?;
  }

  @override
  Future<void> set(String key, dynamic value, {Duration? ttl}) async {
    _data[key] = {
      'value': value,
      'expires_at': ttl != null ? DateTime.now().add(ttl).toIso8601String() : null,
    };
  }

  @override
  Future<void> remove(String key) async => _data.remove(key);

  @override
  bool contains(String key) => _data.containsKey(key);
}

class _FakeOverpass extends OverpassRemoteDataSource {
  _FakeOverpass(this._places) : super(DioClient());

  final List<Place> _places;
  bool shouldFail = false;

  @override
  Future<List<Place>> fetchPlacesInBbox({
    required double south,
    required double west,
    required double north,
    required double east,
    double zoom = 14,
  }) async {
    if (shouldFail) throw Exception('network');
    return _places;
  }
}
