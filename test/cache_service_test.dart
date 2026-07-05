import 'package:flutter_test/flutter_test.dart';
import 'package:wayra/services/cache_store.dart';

void main() {
  test('memory cache expires entries', () async {
    final cache = _MemoryCache();
    await cache.set('key', 'value', ttl: const Duration(milliseconds: 1));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(cache.get<String>('key'), isNull);
  });
}

class _MemoryCache implements CacheStore {
  final _data = <String, Map<String, dynamic>>{};

  @override
  T? get<T>(String key) {
    final entry = _data[key];
    if (entry == null) return null;
    final expiresAt = entry['expires_at'] as String?;
    if (expiresAt != null && DateTime.now().isAfter(DateTime.parse(expiresAt))) {
      _data.remove(key);
      return null;
    }
    return entry['value'] as T?;
  }

  @override
  Future<void> set(String key, dynamic value, {Duration? ttl}) async {
    _data[key] = {
      'value': value,
      'expires_at': ttl != null ? DateTime.now().add(ttl).toIso8601String() : null,
    };
  }

  @override
  Future<void> remove(String key) async => _data.remove(key);

  @override
  bool contains(String key) => _data.containsKey(key);
}
