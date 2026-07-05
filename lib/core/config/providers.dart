import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/dio_client.dart';
import '../../services/cache_service.dart';
import '../../services/location_service.dart';
import '../../services/navigation_service.dart';
import '../../services/supabase_service.dart';
import '../../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorites_repository.dart';
import '../../features/places/data/datasources/overpass_remote_datasource.dart';
import '../../features/places/data/repositories/places_repository_impl.dart';
import '../../features/places/domain/repositories/places_repository.dart';
import '../../features/profile/domain/models/app_user.dart';
import '../../features/reports/data/repositories/reports_repository_impl.dart';
import '../../features/reports/domain/repositories/reports_repository.dart';
import '../../features/search/data/datasources/nominatim_remote_datasource.dart';
import '../../features/search/data/repositories/search_repository_impl.dart';
import '../../features/search/domain/repositories/search_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

final dioClientProvider = Provider((ref) => DioClient());

final cacheServiceProvider = Provider<CacheService?>((ref) {
  if (!CacheService.isInitialized) return null;
  return CacheService.instance;
});

final locationServiceProvider = Provider((ref) => LocationService());

final navigationServiceProvider = Provider((ref) => NavigationService());

final supabaseServiceProvider = Provider((ref) => SupabaseService());

final overpassDataSourceProvider = Provider(
  (ref) => OverpassRemoteDataSource(ref.watch(dioClientProvider)),
);

final nominatimDataSourceProvider = Provider(
  (ref) => NominatimRemoteDataSource(ref.watch(dioClientProvider)),
);

final placesRepositoryProvider = Provider<PlacesRepository>(
  (ref) => PlacesRepositoryImpl(
    remoteDataSource: ref.watch(overpassDataSourceProvider),
    cacheService: ref.watch(cacheServiceProvider),
  ),
);

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepositoryImpl(
    remoteDataSource: ref.watch(nominatimDataSourceProvider),
    cacheService: ref.watch(cacheServiceProvider),
  ),
);

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

final authUserProvider = FutureProvider<AppUser?>((ref) async {
  final supabase = ref.watch(supabaseServiceProvider);
  var user = await supabase.getCurrentUser();
  if (user == null && supabase.isConfigured) {
    user = await supabase.signInAnonymously();
  }
  return user;
});

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeModeOption>(
  (ref) => ThemeModeNotifier(ref.watch(sharedPreferencesProvider)),
);

enum ThemeModeOption { system, light, dark }

class ThemeModeNotifier extends StateNotifier<ThemeModeOption> {
  ThemeModeNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;
  static const _key = 'theme_mode';

  static ThemeModeOption _load(SharedPreferences prefs) {
    final value = prefs.getString(_key);
    return ThemeModeOption.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ThemeModeOption.system,
    );
  }

  Future<void> setMode(ThemeModeOption mode) async {
    state = mode;
    await _prefs.setString(_key, mode.name);
  }
}

final onboardingCompleteProvider = StateNotifierProvider<OnboardingNotifier, bool>(
  (ref) => OnboardingNotifier(ref.watch(sharedPreferencesProvider)),
);

class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier(this._prefs) : super(_prefs.getBool('onboarding_complete') ?? false);

  final SharedPreferences _prefs;

  Future<void> complete() async {
    state = true;
    await _prefs.setBool('onboarding_complete', true);
  }
}

final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  await for (final result in connectivity.onConnectivityChanged) {
    yield result != ConnectivityResult.none;
  }
});
