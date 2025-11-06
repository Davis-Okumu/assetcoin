// ============================================
// FILE: services/cache_service.dart
// ============================================

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'db_service.dart';

class CacheService {
  static const Duration defaultCacheDuration = Duration(hours: 1);

  // Set cache with expiry
  static Future<void> set(
    String key,
    dynamic value, {
    Duration? duration,
  }) async {
    final expiry = DateTime.now().add(duration ?? defaultCacheDuration);
    final cacheData = {'value': value, 'expiry': expiry.toIso8601String()};
    await DbService.setCache(key, jsonEncode(cacheData));
  }

  // Get cache
  static Future<dynamic> get(String key) async {
    final cached = await DbService.getCache(key);
    if (cached == null) return null;

    try {
      final cacheData = jsonDecode(cached);
      final expiry = DateTime.parse(cacheData['expiry']);

      if (DateTime.now().isAfter(expiry)) {
        await DbService.deleteCache(key);
        return null;
      }

      return cacheData['value'];
    } catch (e) {
      return null;
    }
  }

  // Delete specific cache
  static Future<void> delete(String key) async {
    await DbService.deleteCache(key);
  }

  // Clear all cache
  static Future<void> clearAll() async {
    await DbService.clearCache();
  }

  // Check if cache exists and is valid
  static Future<bool> has(String key) async {
    final value = await get(key);
    return value != null;
  }

  // Set with no expiry
  static Future<void> setPermanent(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(value));
  }

  // Get permanent cache
  static Future<dynamic> getPermanent(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(key);
    if (value == null) return null;
    return jsonDecode(value);
  }

  // Cache user data
  static Future<void> cacheUserData(Map<String, dynamic> userData) async {
    await set('user_data', userData, duration: Duration(days: 7));
  }

  // Get cached user data
  static Future<Map<String, dynamic>?> getCachedUserData() async {
    final data = await get('user_data');
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  // Cache assets
  static Future<void> cacheAssets(List<Map<String, dynamic>> assets) async {
    await set('assets', assets, duration: Duration(minutes: 30));
  }

  // Get cached assets
  static Future<List<Map<String, dynamic>>?> getCachedAssets() async {
    final data = await get('assets');
    return data != null ? List<Map<String, dynamic>>.from(data) : null;
  }

  // Cache wallet data
  static Future<void> cacheWalletData(Map<String, dynamic> wallet) async {
    await set('wallet', wallet, duration: Duration(minutes: 15));
  }

  // Get cached wallet data
  static Future<Map<String, dynamic>?> getCachedWalletData() async {
    final data = await get('wallet');
    return data != null ? Map<String, dynamic>.from(data) : null;
  }
}
