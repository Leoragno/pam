import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'cache_store.dart';

class CacheService implements CacheStore {
  CacheService._();
  static CacheService? _instance;
  static CacheService get instance {
    if (_instance == null) {
      throw StateError('CacheService not initialized. Call CacheService.init() first.');
    }
    return _instance!;
  }

  static bool get isInitialized => _instance != null;

  static const String _boxName = 'wayra_cache';
  late Box<dynamic> _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _instance = CacheService._();
    _instance!._box = await Hive.openBox(_boxName);
  }

  @override
  Future<void> set(String key, dynamic value, {Duration? ttl}) async {
    final expiresAt = ttl != null ? DateTime.now().add(ttl).toIso8601String() : null;
    await _box.put(key, {
      'value': value,
      'expires_at': expiresAt,
    });
  }

  @override
  T? get<T>(String key) {
    final entry = _box.get(key);
    if (entry == null) return null;
    if (entry is! Map) return null;
    final expiresAt = entry['expires_at'] as String?;
    if (expiresAt != null) {
      final expiry = DateTime.tryParse(expiresAt);
      if (expiry != null && DateTime.now().isAfter(expiry)) {
        _box.delete(key);
        return null;
      }
    }
    return entry['value'] as T?;
  }

  @override
  Future<void> remove(String key) => _box.delete(key);

  @override
  bool contains(String key) => _box.containsKey(key);

  Future<void> clear() => _box.clear();

  void debugLog(String message) {
    if (kDebugMode) debugPrint('[Cache] $message');
  }
}
