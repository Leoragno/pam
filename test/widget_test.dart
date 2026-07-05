import 'package:flutter_test/flutter_test.dart';
import 'package:wayra/features/places/domain/models/place_category.dart';

void main() {
  test('PlaceCategory has filter chips', () {
    expect(PlaceCategoryX.filterChips, isNotEmpty);
  });
}
