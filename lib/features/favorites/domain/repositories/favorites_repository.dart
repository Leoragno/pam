import '../../../places/domain/models/place.dart';
import '../models/favorite_place.dart';

abstract class FavoritesRepository {
  Future<List<FavoritePlace>> getFavorites();
  Future<bool> isFavorite(String placeId);
  Future<void> addFavorite(Place place);
  Future<void> removeFavorite(String placeId);
}
