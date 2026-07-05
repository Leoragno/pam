import 'package:latlong2/latlong.dart';
import '../../domain/models/place.dart';
import '../../domain/models/place_category.dart';
import '../../domain/models/place_opening_hours.dart';

/// Normalizza elementi OSM Overpass/Nominatim nel modello Place.
class PlaceMapper {
  const PlaceMapper._();

  static Place fromOverpassElement(Map<String, dynamic> element) {
    final tags = Map<String, String>.from(
      (element['tags'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {},
    );
    final lat = _extractLat(element);
    final lon = _extractLon(element);
    final id = '${element['type'] ?? 'node'}/${element['id'] ?? '${lat}_$lon'}';
    final name = _extractName(tags);
    final category = _categoryFromTags(tags);
    final address = _buildAddress(tags);
    final openingHours = PlaceOpeningHours.fromOsm(tags['opening_hours']);

    return Place(
      id: id,
      name: name,
      latitude: lat,
      longitude: lon,
      category: category,
      address: address,
      phone: tags['phone'] ?? tags['contact:phone'],
      website: tags['website'] ?? tags['contact:website'],
      openingHours: openingHours,
      importance: _importance(tags, category),
      tags: tags,
      source: 'osm',
    );
  }

  static Place fromNominatim(Map<String, dynamic> json) {
    final lat = double.tryParse(json['lat']?.toString() ?? '') ?? 0;
    final lon = double.tryParse(json['lon']?.toString() ?? '') ?? 0;
    final type = json['type']?.toString() ?? 'place';
    final category = _categoryFromNominatim(type, json['class']?.toString());
    final address = json['display_name']?.toString();

    return Place(
      id: 'nominatim/${json['place_id'] ?? '${lat}_$lon'}',
      name: json['name']?.toString() ?? _shortAddress(address) ?? 'Luogo',
      latitude: lat,
      longitude: lon,
      category: category,
      address: address,
      importance: (json['importance'] as num?)?.toDouble() ?? 0.5,
      source: 'nominatim',
    );
  }

  static double _extractLat(Map<String, dynamic> element) {
    if (element['lat'] != null) return (element['lat'] as num).toDouble();
    if (element['center'] != null) {
      return (element['center']['lat'] as num).toDouble();
    }
    return 0;
  }

  static double _extractLon(Map<String, dynamic> element) {
    if (element['lon'] != null) return (element['lon'] as num).toDouble();
    if (element['center'] != null) {
      return (element['center']['lon'] as num).toDouble();
    }
    return 0;
  }

  static String _extractName(Map<String, String> tags) {
    return tags['name'] ??
        tags['brand'] ??
        tags['operator'] ??
        tags['amenity'] ??
        tags['shop'] ??
        tags['tourism'] ??
        'Luogo senza nome';
  }

  static String? _buildAddress(Map<String, String> tags) {
    final parts = <String>[
      if (tags['addr:street'] != null) '${tags['addr:street']}',
      if (tags['addr:housenumber'] != null) tags['addr:housenumber']!,
      if (tags['addr:city'] != null) tags['addr:city']!,
      if (tags['addr:postcode'] != null) tags['addr:postcode']!,
    ];
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  static PlaceCategory _categoryFromTags(Map<String, String> tags) {
    final amenity = tags['amenity'];
    final shop = tags['shop'];
    final tourism = tags['tourism'];
    final railway = tags['railway'];
    final highway = tags['highway'];
    final pt = tags['public_transport'];

    if (amenity == 'restaurant' || amenity == 'fast_food') {
      return PlaceCategory.restaurant;
    }
    if (amenity == 'bar' || amenity == 'cafe' || amenity == 'pub') {
      return PlaceCategory.bar;
    }
    if (amenity == 'fuel') return PlaceCategory.fuel;
    if (amenity == 'parking') return PlaceCategory.parking;
    if (shop == 'supermarket' || amenity == 'marketplace') {
      return PlaceCategory.supermarket;
    }
    if (amenity == 'pharmacy') return PlaceCategory.pharmacy;
    if (amenity == 'bank' || amenity == 'atm') return PlaceCategory.bank;
    if (tourism == 'hotel' || tourism == 'motel' || tourism == 'guest_house') {
      return PlaceCategory.hotel;
    }
    if (amenity == 'hospital' || amenity == 'clinic') {
      return PlaceCategory.hospital;
    }
    if (amenity == 'school' || amenity == 'university' || amenity == 'college') {
      return PlaceCategory.school;
    }
    if (shop != null) return PlaceCategory.shop;
    if (tourism == 'attraction' || tourism == 'museum' || tourism == 'viewpoint') {
      return PlaceCategory.attraction;
    }
    if (railway == 'station' ||
        highway == 'bus_stop' ||
        pt == 'stop_position' ||
        pt == 'platform' ||
        amenity == 'bus_station') {
      return PlaceCategory.transit;
    }
    if (amenity == 'townhall' ||
        amenity == 'post_office' ||
        amenity == 'library' ||
        amenity == 'police' ||
        amenity == 'fire_station') {
      return PlaceCategory.publicService;
    }
    return PlaceCategory.other;
  }

  static PlaceCategory _categoryFromNominatim(String type, String? osmClass) {
    if (type == 'city' || type == 'town' || type == 'village') {
      return PlaceCategory.other;
    }
    if (osmClass == 'amenity') return PlaceCategory.other;
    return PlaceCategory.other;
  }

  static double _importance(Map<String, String> tags, PlaceCategory category) {
    var score = 1.0;
    if (tags.containsKey('name')) score += 2;
    if (tags.containsKey('brand')) score += 1;
    if (tags.containsKey('opening_hours')) score += 0.5;
    score += category.index * 0.1;
    return score;
  }

  static String? _shortAddress(String? full) {
    if (full == null) return null;
    final parts = full.split(',');
    return parts.isNotEmpty ? parts.first.trim() : full;
  }

  static List<Place> withDistances(List<Place> places, LatLng? userLocation) {
    if (userLocation == null) return places;
    const distance = Distance();
    return places
        .map((p) => p.copyWith(
              distanceMeters: distance(userLocation, p.location),
            ))
        .toList()
      ..sort((a, b) => (a.distanceMeters ?? double.infinity)
          .compareTo(b.distanceMeters ?? double.infinity));
  }

  static List<Place> sortAndLimit(
    List<Place> places, {
    PlaceCategory? filter,
    int limit = 200,
  }) {
    var result = places;
    if (filter != null && filter != PlaceCategory.other) {
      result = result.where((p) => p.category == filter).toList();
    }
    result.sort((a, b) {
      final imp = b.importance.compareTo(a.importance);
      if (imp != 0) return imp;
      return (a.distanceMeters ?? double.infinity)
          .compareTo(b.distanceMeters ?? double.infinity);
    });
    if (result.length > limit) return result.sublist(0, limit);
    return result;
  }
}
