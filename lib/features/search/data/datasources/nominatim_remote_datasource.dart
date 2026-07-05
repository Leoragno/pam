import 'package:dio/dio.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/dio_client.dart';
import '../../../places/domain/models/place.dart';
import '../../../places/data/mappers/place_mapper.dart';

class NominatimRemoteDataSource {
  NominatimRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<List<Place>> search(String query, {double? lat, double? lon}) async {
    try {
      final response = await _dioClient.dio.get(
        '${AppConfig.instance.nominatimApiUrl}/search',
        queryParameters: {
          'q': query,
          'format': 'json',
          'addressdetails': 1,
          'limit': 20,
          if (lat != null && lon != null) ...{
            'lat': lat,
            'lon': lon,
          },
        },
        options: Options(
          headers: {'User-Agent': AppConfig.instance.nominatimUserAgent},
        ),
      );

      final results = (response.data as List?) ?? [];
      return results
          .whereType<Map>()
          .map((e) => PlaceMapper.fromNominatim(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _dioClient.mapDioError(e);
    }
  }

  Future<Place?> reverseGeocode(double lat, double lon) async {
    try {
      final response = await _dioClient.dio.get(
        '${AppConfig.instance.nominatimApiUrl}/reverse',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'format': 'json',
        },
        options: Options(
          headers: {'User-Agent': AppConfig.instance.nominatimUserAgent},
        ),
      );
      if (response.data is! Map) return null;
      return PlaceMapper.fromNominatim(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw _dioClient.mapDioError(e);
    }
  }
}
