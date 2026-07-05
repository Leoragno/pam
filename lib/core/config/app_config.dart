/// Configurazione centralizzata da .env e --dart-define.
class AppConfig {
  AppConfig._({
    required this.mapTileUrl,
    required this.mapTileAttribution,
    required this.mapTileUrlDark,
    required this.overpassApiUrl,
    required this.nominatimApiUrl,
    required this.nominatimUserAgent,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.poiCacheTtlMinutes,
    required this.searchCacheTtlMinutes,
    required this.mapDebounceMs,
    required this.networkTimeoutSeconds,
  });

  final String mapTileUrl;
  final String mapTileAttribution;
  final String mapTileUrlDark;
  final String overpassApiUrl;
  final String nominatimApiUrl;
  final String nominatimUserAgent;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final int poiCacheTtlMinutes;
  final int searchCacheTtlMinutes;
  final int mapDebounceMs;
  final int networkTimeoutSeconds;

  static AppConfig? _instance;

  static AppConfig get instance {
    assert(_instance != null, 'AppConfig not initialized. Call AppConfig.init() first.');
    return _instance!;
  }

  static void init(Map<String, String> env) {
    _instance = AppConfig._(
      mapTileUrl: _resolve('MAP_TILE_URL', env,
          defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
      mapTileAttribution: _resolve('MAP_TILE_ATTRIBUTION', env,
          defaultValue: '© OpenStreetMap contributors'),
      mapTileUrlDark: _resolve('MAP_TILE_URL_DARK', env,
          defaultValue: 'https://basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'),
      overpassApiUrl: _resolve('OVERPASS_API_URL', env,
          defaultValue: 'https://overpass-api.de/api/interpreter'),
      nominatimApiUrl: _resolve('NOMINATIM_API_URL', env,
          defaultValue: 'https://nominatim.openstreetmap.org'),
      nominatimUserAgent: _resolve('NOMINATIM_USER_AGENT', env,
          defaultValue: 'Wayra/1.0'),
      supabaseUrl: _resolve('SUPABASE_URL', env, defaultValue: ''),
      supabaseAnonKey: _resolve('SUPABASE_ANON_KEY', env, defaultValue: ''),
      poiCacheTtlMinutes:
          int.tryParse(_resolve('POI_CACHE_TTL_MINUTES', env, defaultValue: '15')) ?? 15,
      searchCacheTtlMinutes:
          int.tryParse(_resolve('SEARCH_CACHE_TTL_MINUTES', env, defaultValue: '30')) ?? 30,
      mapDebounceMs:
          int.tryParse(_resolve('MAP_DEBOUNCE_MS', env, defaultValue: '600')) ?? 600,
      networkTimeoutSeconds:
          int.tryParse(_resolve('NETWORK_TIMEOUT_SECONDS', env, defaultValue: '30')) ?? 30,
    );
  }

  static String _resolve(String key, Map<String, String> env, {required String defaultValue}) {
    final fromDefine = String.fromEnvironment(key);
    if (fromDefine.isNotEmpty) return fromDefine;
    return env[key] ?? defaultValue;
  }

  bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.contains('placeholder');
}
