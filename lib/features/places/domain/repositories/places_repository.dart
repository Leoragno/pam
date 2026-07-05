import 'package:latlong2/latlong.dart';
import '../models/place.dart';
import '../models/place_category.dart';

abstract class PlacesRepository {
  Future<List<Place>> getPlacesInViewport({
    required double south,
    required double west,
    required double north,
    required double east,
    double zoom = 14,
    PlaceCategory? categoryFilter,
    LatLng? userLocation,
  });

  void cancelPendingRequests();
}
