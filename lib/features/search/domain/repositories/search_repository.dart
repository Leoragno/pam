import 'package:latlong2/latlong.dart';
import '../models/search_result.dart';

abstract class SearchRepository {
  Future<List<SearchResult>> search(String query, {LatLng? userLocation});
}
