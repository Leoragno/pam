import 'package:flutter/material.dart';

enum PlaceCategory {
  restaurant,
  bar,
  fuel,
  parking,
  supermarket,
  pharmacy,
  bank,
  hotel,
  hospital,
  school,
  shop,
  attraction,
  transit,
  publicService,
  other,
}

extension PlaceCategoryX on PlaceCategory {
  String get id => switch (this) {
        PlaceCategory.restaurant => 'restaurant',
        PlaceCategory.bar => 'bar',
        PlaceCategory.fuel => 'fuel',
        PlaceCategory.parking => 'parking',
        PlaceCategory.supermarket => 'supermarket',
        PlaceCategory.pharmacy => 'pharmacy',
        PlaceCategory.bank => 'bank',
        PlaceCategory.hotel => 'hotel',
        PlaceCategory.hospital => 'hospital',
        PlaceCategory.school => 'school',
        PlaceCategory.shop => 'shop',
        PlaceCategory.attraction => 'attraction',
        PlaceCategory.transit => 'transit',
        PlaceCategory.publicService => 'public_service',
        PlaceCategory.other => 'other',
      };

  String get labelIt => switch (this) {
        PlaceCategory.restaurant => 'Ristoranti',
        PlaceCategory.bar => 'Bar',
        PlaceCategory.fuel => 'Benzinai',
        PlaceCategory.parking => 'Parcheggi',
        PlaceCategory.supermarket => 'Supermercati',
        PlaceCategory.pharmacy => 'Farmacie',
        PlaceCategory.bank => 'Banche',
        PlaceCategory.hotel => 'Hotel',
        PlaceCategory.hospital => 'Ospedali',
        PlaceCategory.school => 'Scuole',
        PlaceCategory.shop => 'Negozi',
        PlaceCategory.attraction => 'Attrazioni',
        PlaceCategory.transit => 'Trasporti',
        PlaceCategory.publicService => 'Servizi pubblici',
        PlaceCategory.other => 'Altro',
      };

  IconData get icon => switch (this) {
        PlaceCategory.restaurant => Icons.restaurant_rounded,
        PlaceCategory.bar => Icons.local_bar_rounded,
        PlaceCategory.fuel => Icons.local_gas_station_rounded,
        PlaceCategory.parking => Icons.local_parking_rounded,
        PlaceCategory.supermarket => Icons.shopping_cart_rounded,
        PlaceCategory.pharmacy => Icons.local_pharmacy_rounded,
        PlaceCategory.bank => Icons.account_balance_rounded,
        PlaceCategory.hotel => Icons.hotel_rounded,
        PlaceCategory.hospital => Icons.local_hospital_rounded,
        PlaceCategory.school => Icons.school_rounded,
        PlaceCategory.shop => Icons.storefront_rounded,
        PlaceCategory.attraction => Icons.attractions_rounded,
        PlaceCategory.transit => Icons.directions_transit_rounded,
        PlaceCategory.publicService => Icons.account_balance_outlined,
        PlaceCategory.other => Icons.place_rounded,
      };

  static PlaceCategory fromId(String? id) {
    return PlaceCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => PlaceCategory.other,
    );
  }

  static List<PlaceCategory> get filterChips => [
        PlaceCategory.restaurant,
        PlaceCategory.fuel,
        PlaceCategory.parking,
        PlaceCategory.bar,
        PlaceCategory.supermarket,
        PlaceCategory.pharmacy,
        PlaceCategory.hotel,
        PlaceCategory.other,
      ];
}
