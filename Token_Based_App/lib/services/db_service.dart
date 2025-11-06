// ============================================
// FILE: services/db_service.dart
// ============================================

import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbService {
  static Database? _database;
  static const String dbName = 'asset_tokenization.db';

  // Get database instance
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), dbName);
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // Create tables
  static Future<void> _onCreate(Database db, int version) async {
    // Cache table
    await db.execute('''
CREATE TABLE cache (
key TEXT PRIMARY KEY,
value TEXT NOT NULL,
timestamp INTEGER NOT NULL
)
''');

    // User data table
    await db.execute('''
CREATE TABLE user_data (
id INTEGER PRIMARY KEY,
data TEXT NOT NULL,
synced INTEGER DEFAULT 0
)
''');

    // Offline transactions
    await db.execute('''
CREATE TABLE offline_transactions (
id INTEGER PRIMARY KEY AUTOINCREMENT,
data TEXT NOT NULL,
created_at INTEGER NOT NULL,
synced INTEGER DEFAULT 0
)
''');
  }

  // Insert or update cache
  static Future<void> setCache(String key, String value) async {
    final db = await database;
    await db.insert('cache', {
      'key': key,
      'value': value,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get cache
  static Future<String?> getCache(String key, {Duration? maxAge}) async {
    final db = await database;
    final result = await db.query('cache', where: 'key = ?', whereArgs: [key]);

    if (result.isEmpty) return null;

    final timestamp = result.first['timestamp'] as int;
    if (maxAge != null) {
      final age = DateTime.now().millisecondsSinceEpoch - timestamp;
      if (age > maxAge.inMilliseconds) {
        await deleteCache(key);
        return null;
      }
    }

    return result.first['value'] as String;
  }

  // Delete cache
  static Future<void> deleteCache(String key) async {
    final db = await database;
    await db.delete('cache', where: 'key = ?', whereArgs: [key]);
  }

  // Clear all cache
  static Future<void> clearCache() async {
    final db = await database;
    await db.delete('cache');
  }

  // Save offline transaction
  static Future<void> saveOfflineTransaction(String data) async {
    final db = await database;
    await db.insert('offline_transactions', {
      'data': data,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'synced': 0,
    });
  }

  // Get unsynced transactions
  static Future<List<Map<String, dynamic>>> getUnsyncedTransactions() async {
    final db = await database;
    return await db.query(
      'offline_transactions',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  // Mark transaction as synced
  static Future<void> markTransactionSynced(int id) async {
    final db = await database;
    await db.update(
      'offline_transactions',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Clear database
  static Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('cache');
    await db.delete('user_data');
    await db.delete('offline_transactions');
  }

  // Close database
  static Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
