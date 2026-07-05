import 'package:latlong2/latlong.dart';

class MapViewport {
  const MapViewport({
    required this.southWest,
    required this.northEast,
    required this.zoom,
    required this.center,
  });

  final LatLng southWest;
  final LatLng northEast;
  final double zoom;
  final LatLng center;

  String get cacheKey {
    final swLat = southWest.latitude.toStringAsFixed(3);
    final swLng = southWest.longitude.toStringAsFixed(3);
    final neLat = northEast.latitude.toStringAsFixed(3);
    final neLng = northEast.longitude.toStringAsFixed(3);
    final z = zoom.toStringAsFixed(1);
    return '$swLat,$swLng,$neLat,$neLng,$z';
  }

  bool contains(LatLng point) {
    return point.latitude >= southWest.latitude &&
        point.latitude <= northEast.latitude &&
        point.longitude >= southWest.longitude &&
        point.longitude <= northEast.longitude;
  }
}

enum MapStyle { light, dark }

extension MapStyleX on MapStyle {
  String get label => switch (this) {
        MapStyle.light => 'Chiaro',
        MapStyle.dark => 'Scuro',
      };
}
