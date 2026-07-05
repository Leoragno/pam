import 'package:equatable/equatable.dart';
import '../../../places/domain/models/place.dart';
import '../../../places/domain/models/place_category.dart';

class FavoritePlace extends Equatable {
  const FavoritePlace({
    required this.id,
    required this.userId,
    required this.placeId,
    required this.placeName,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.address,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String placeId;
  final String placeName;
  final String category;
  final double latitude;
  final double longitude;
  final String? address;
  final DateTime createdAt;

  factory FavoritePlace.fromJson(Map<String, dynamic> json) {
    return FavoritePlace(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      placeId: json['place_id']?.toString() ?? '',
      placeName: json['place_name']?.toString() ?? '',
      category: json['category']?.toString() ?? 'other',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      address: json['address']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'place_id': placeId,
        'place_name': placeName,
        'category': category,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
      };

  Place toPlace() => Place(
        id: placeId,
        name: placeName,
        latitude: latitude,
        longitude: longitude,
        category: PlaceCategoryX.fromId(category),
        address: address,
      );

  @override
  List<Object?> get props => [id, placeId, userId];
}
