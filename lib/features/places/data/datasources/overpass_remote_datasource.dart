import 'package:dio/dio.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/models/place.dart';
import '../../domain/models/place_category.dart';
import '../mappers/place_mapper.dart';

/// Costruisce query Overpass per bounding box e categorie OSM.
class OverpassQueryBuilder {
  static String buildBboxQuery({
    required double south,
    required double west,
    required double north,
    required double east,
    double zoom = 14,
  }) {
    final bbox = '$south,$west,$north,$east';
    final limit = zoom < 12 ? 80 : (zoom < 14 ? 120 : AppConstants.maxPoisPerRequest);

    return '''
[out:json][timeout:25];
(
  node["amenity"~"restaurant|fast_food|bar|cafe|fuel|parking|pharmacy|bank|atm|hospital|school|university|college|bus_station|townhall|post_office|library|police|fire_station"]($bbox);
  way["amenity"~"restaurant|fast_food|bar|cafe|fuel|parking|pharmacy|bank|atm|hospital|school|university|college|bus_station|townhall|post_office|library|police|fire_station"]($bbox);
  node["shop"~"supermarket|.*"]($bbox);
  way["shop"~"supermarket|.*"]($bbox);
  node["tourism"~"hotel|motel|guest_house|attraction|museum|viewpoint"]($bbox);
  way["tourism"~"hotel|motel|guest_house|attraction|museum|viewpoint"]($bbox);
  node["railway"="station"]($bbox);
  node["highway"="bus_stop"]($bbox);
  node["public_transport"~"stop_position|platform"]($bbox);
);
out center $limit;
''';
  }

  static String categoryFilter(PlaceCategory? category) => category?.id ?? 'all';
}

class OverpassRemoteDataSource {
  OverpassRemoteDataSource(this._dioClient);

  final DioClient _dioClient;
  CancelToken? _cancelToken;

  Future<List<Place>> fetchPlacesInBbox({
    required double south,
    required double west,
    required double north,
    required double east,
    double zoom = 14,
  }) async {
    _cancelToken?.cancel('Nuova richiesta mappa');
    _cancelToken = CancelToken();
    final query = OverpassQueryBuilder.buildBboxQuery(
      south: south,
      west: west,
      north: north,
      east: east,
      zoom: zoom,
    );

    try {
      final response = await _dioClient.dio.post(
        AppConfig.instance.overpassApiUrl,
        data: {'data': query}, // Overpass si aspetta 'data' come parametro form
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
        ),
        cancelToken: _cancelToken,
      );

      final elements = (response.data['elements'] as List?) ?? [];
      final places = elements
          .whereType<Map>()
          .map((e) => PlaceMapper.fromOverpassElement(Map<String, dynamic>.from(e)))
          .toList();
      return places.where((p) => p.latitude != 0 && p.longitude != 0).toList();
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      throw _dioClient.mapDioError(e);
    }
  }

  void cancelPending() {
    _cancelToken?.cancel('Annullato');
    _cancelToken = null;
  }
}
