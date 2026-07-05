import 'package:equatable/equatable.dart';
import '../../../places/domain/models/place.dart';
import '../../../places/domain/models/place_category.dart';

enum SearchResultType { place, address, city }

class SearchResult extends Equatable {
  const SearchResult({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.place,
  });

  final String id;
  final String title;
  final String subtitle;
  final SearchResultType type;
  final Place place;

  String get typeLabel => switch (type) {
        SearchResultType.place => place.category.labelIt,
        SearchResultType.address => 'Indirizzo',
        SearchResultType.city => 'Città',
      };

  @override
  List<Object?> get props => [id, title, type];
}

SearchResultType searchTypeFromNominatim(String? type, String? osmClass) {
  if (type == 'city' || type == 'town' || type == 'village' || type == 'administrative') {
    return SearchResultType.city;
  }
  if (osmClass == 'building' || osmClass == 'place') {
    return SearchResultType.address;
  }
  return SearchResultType.place;
}
