import 'package:flutter_test/flutter_test.dart';
import 'package:wayra/features/places/data/mappers/place_mapper.dart';
import 'package:wayra/features/places/domain/models/place_category.dart';

void main() {
  group('PlaceMapper', () {
    test('normalizes Overpass node with amenity restaurant', () {
      final place = PlaceMapper.fromOverpassElement({
        'type': 'node',
        'id': 12345,
        'lat': 41.9,
        'lon': 12.5,
        'tags': {
          'amenity': 'restaurant',
          'name': 'Trattoria Roma',
          'addr:street': 'Via Roma',
          'addr:city': 'Roma',
        },
      });

      expect(place.name, 'Trattoria Roma');
      expect(place.category, PlaceCategory.restaurant);
      expect(place.latitude, 41.9);
      expect(place.address, contains('Via Roma'));
    });

    test('handles missing name without crash', () {
      final place = PlaceMapper.fromOverpassElement({
        'type': 'node',
        'id': 1,
        'lat': 0,
        'lon': 0,
        'tags': {'amenity': 'fuel'},
      });

      expect(place.name, isNotEmpty);
      expect(place.category, PlaceCategory.fuel);
    });

    test('sortAndLimit filters by category', () {
      final places = [
        PlaceMapper.fromOverpassElement({
          'type': 'node',
          'id': 1,
          'lat': 1,
          'lon': 1,
          'tags': {'amenity': 'restaurant', 'name': 'A'},
        }),
        PlaceMapper.fromOverpassElement({
          'type': 'node',
          'id': 2,
          'lat': 2,
          'lon': 2,
          'tags': {'amenity': 'fuel', 'name': 'B'},
        }),
      ];

      final filtered = PlaceMapper.sortAndLimit(
        places,
        filter: PlaceCategory.restaurant,
      );

      expect(filtered.length, 1);
      expect(filtered.first.category, PlaceCategory.restaurant);
    });
  });
}
