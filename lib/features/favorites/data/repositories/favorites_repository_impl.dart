import '../../../../services/supabase_service.dart';
import '../../../places/domain/models/place.dart';
import '../../../places/domain/models/place_category.dart';
import '../../domain/models/favorite_place.dart';
import '../../domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._supabase);

  final SupabaseService _supabase;
  final List<FavoritePlace> _localFavorites = [];

  @override
  Future<List<FavoritePlace>> getFavorites() async {
    if (!_supabase.isConfigured || _supabase.client == null) {
      return List.unmodifiable(_localFavorites);
    }
    final userId = _supabase.client!.auth.currentUser?.id;
    if (userId == null) return [];

    final data = await _supabase.client!
        .from('favorites')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => FavoritePlace.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<bool> isFavorite(String placeId) async {
    final favorites = await getFavorites();
    return favorites.any((f) => f.placeId == placeId);
  }

  @override
  Future<void> addFavorite(Place place) async {
    if (!_supabase.isConfigured || _supabase.client == null) {
      _localFavorites.add(FavoritePlace(
        id: place.id,
        userId: 'local',
        placeId: place.id,
        placeName: place.name,
        category: place.category.id,
        latitude: place.latitude,
        longitude: place.longitude,
        address: place.address,
        createdAt: DateTime.now(),
      ));
      return;
    }
    final userId = _supabase.client!.auth.currentUser?.id;
    if (userId == null) throw StateError('Utente non autenticato');

    await _supabase.client!.from('favorites').upsert({
      'user_id': userId,
      'place_id': place.id,
      'place_name': place.name,
      'category': place.category.id,
      'latitude': place.latitude,
      'longitude': place.longitude,
      'address': place.address,
    });
  }

  @override
  Future<void> removeFavorite(String placeId) async {
    if (!_supabase.isConfigured || _supabase.client == null) {
      _localFavorites.removeWhere((f) => f.placeId == placeId);
      return;
    }
    final userId = _supabase.client!.auth.currentUser?.id;
    if (userId == null) return;
    await _supabase.client!
        .from('favorites')
        .delete()
        .eq('user_id', userId)
        .eq('place_id', placeId);
  }
}
