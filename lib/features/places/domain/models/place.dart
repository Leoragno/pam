import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import 'place_category.dart';
import 'place_opening_hours.dart';
import 'place_photo.dart';

class Place extends Equatable {
  const Place({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.category = PlaceCategory.other,
    this.address,
    this.phone,
    this.website,
    this.openingHours,
    this.photos = const [],
    this.importance = 0,
    this.distanceMeters,
    this.tags = const {},
    this.source = 'osm',
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final PlaceCategory category;
  final String? address;
  final String? phone;
  final String? website;
  final PlaceOpeningHours? openingHours;
  final List<PlacePhoto> photos;
  final double importance;
  final double? distanceMeters;
  final Map<String, String> tags;
  final String source;

  LatLng get location => LatLng(latitude, longitude);

  String get displayAddress => address?.trim().isNotEmpty == true
      ? address!
      : '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  String? get distanceLabel {
    if (distanceMeters == null) return null;
    final m = distanceMeters!;
    if (m < 1000) return '${m.round()} m';
    return '${(m / 1000).toStringAsFixed(1)} km';
  }

  Place copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    PlaceCategory? category,
    String? address,
    String? phone,
    String? website,
    PlaceOpeningHours? openingHours,
    List<PlacePhoto>? photos,
    double? importance,
    double? distanceMeters,
    Map<String, String>? tags,
    String? source,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      openingHours: openingHours ?? this.openingHours,
      photos: photos ?? this.photos,
      importance: importance ?? this.importance,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      tags: tags ?? this.tags,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'category': category.id,
        'address': address,
        'phone': phone,
        'website': website,
        'opening_hours': openingHours?.raw,
        'importance': importance,
        'tags': tags,
        'source': source,
      };

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Luogo senza nome',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      category: PlaceCategoryX.fromId(json['category']?.toString()),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),
      website: json['website']?.toString(),
      openingHours: json['opening_hours'] != null
          ? PlaceOpeningHours(raw: json['opening_hours']?.toString())
          : null,
      importance: (json['importance'] as num?)?.toDouble() ?? 0,
      tags: Map<String, String>.from(
        (json['tags'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {},
      ),
      source: json['source']?.toString() ?? 'cache',
    );
  }

  @override
  List<Object?> get props => [id, name, latitude, longitude, category];
}
