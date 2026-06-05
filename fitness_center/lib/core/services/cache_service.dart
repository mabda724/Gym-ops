import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  static const String _cacheBoxName = 'app_cache';
  static const Duration _defaultTTL = Duration(minutes: 5);
  
  late Box _cacheBox;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    
    try {
      await Hive.initFlutter();
      _cacheBox = await Hive.openBox(_cacheBoxName);
      _initialized = true;
    } catch (e) {
      throw Exception('Failed to initialize cache: $e');
    }
  }

  Future<void> set(
    String key,
    dynamic value, {
    Duration ttl = _defaultTTL,
  }) async {
    await _ensureInitialized();
    
    final cacheEntry = {
      'value': value,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'ttl': ttl.inMilliseconds,
    };
    
    await _cacheBox.put(key, jsonEncode(cacheEntry));
  }

  Future<T?> get<T>(String key) async {
    await _ensureInitialized();
    
    final cached = _cacheBox.get(key);
    if (cached == null) return null;
    
    try {
      final entry = jsonDecode(cached as String);
      final timestamp = entry['timestamp'] as int;
      final ttl = entry['ttl'] as int;
      
      if (DateTime.now().millisecondsSinceEpoch - timestamp > ttl) {
        await _cacheBox.delete(key);
        return null;
      }
      
      return entry['value'] as T;
    } catch (e) {
      await _cacheBox.delete(key);
      return null;
    }
  }

  Future<bool> contains(String key) async {
    await _ensureInitialized();
    return _cacheBox.containsKey(key);
  }

  Future<void> remove(String key) async {
    await _ensureInitialized();
    await _cacheBox.delete(key);
  }

  Future<void> clear() async {
    await _ensureInitialized();
    await _cacheBox.clear();
  }

  Future<void> clearExpired() async {
    await _ensureInitialized();
    
    final now = DateTime.now().millisecondsSinceEpoch;
    final keysToDelete = <dynamic>[];
    
    for (final key in _cacheBox.keys) {
      final cached = _cacheBox.get(key);
      if (cached != null) {
        try {
          final entry = jsonDecode(cached as String);
          final timestamp = entry['timestamp'] as int;
          final ttl = entry['ttl'] as int;
          
          if (now - timestamp > ttl) {
            keysToDelete.add(key);
          }
        } catch (e) {
          keysToDelete.add(key);
        }
      }
    }
    
    for (final key in keysToDelete) {
      await _cacheBox.delete(key);
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }

  Future<void> cacheMembers(List<Map<String, dynamic>> members) async {
    await set('members', members, ttl: const Duration(minutes: 10));
  }

  Future<List<Map<String, dynamic>>?> getCachedMembers() async {
    return await get<List<Map<String, dynamic>>>('members');
  }

  Future<void> cachePurchases(List<Map<String, dynamic>> purchases) async {
    await set('purchases', purchases, ttl: const Duration(minutes: 5));
  }

  Future<List<Map<String, dynamic>>?> getCachedPurchases() async {
    return await get<List<Map<String, dynamic>>>('purchases');
  }
}

final cacheService = CacheService();
