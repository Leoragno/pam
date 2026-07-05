abstract class CacheStore {
  Future<void> set(String key, dynamic value, {Duration? ttl});
  T? get<T>(String key);
  Future<void> remove(String key);
  bool contains(String key);
}
