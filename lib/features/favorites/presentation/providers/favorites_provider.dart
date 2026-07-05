import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/providers.dart';
import '../../domain/models/favorite_place.dart';
import '../../../places/domain/models/place.dart';

final favoritesProvider = FutureProvider<List<FavoritePlace>>((ref) async {
  final repo = ref.watch(favoritesRepositoryProvider);
  return repo.getFavorites();
});

final isFavoriteProvider = FutureProvider.family<bool, String>((ref, placeId) async {
  final repo = ref.watch(favoritesRepositoryProvider);
  return repo.isFavorite(placeId);
});

class FavoritesActions {
  FavoritesActions(this._ref);
  final Ref _ref;

  Future<void> toggle(Place place, bool isFavorite) async {
    final repo = _ref.read(favoritesRepositoryProvider);
    if (isFavorite) {
      await repo.removeFavorite(place.id);
    } else {
      await repo.addFavorite(place);
    }
    _ref.invalidate(favoritesProvider);
    _ref.invalidate(isFavoriteProvider(place.id));
  }
}

final favoritesActionsProvider = Provider((ref) => FavoritesActions(ref));
