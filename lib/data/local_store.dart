import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// 本地存储统一入口：
/// - SharedPreferences：聊天记录、筛选偏好等键值数据
/// - sqflite：饮品记录表，支持条件查询与版本迁移
/// 知识点：第 10 章文件 / 键值 / 数据库与迁移。
class LocalStore {
  LocalStore._();
  static final LocalStore instance = LocalStore._();

  static const _dbName = 'bloom_brew.db';
  static const _dbVersion = 2;
  static const kChatKey = 'chat_history';
  static const kFilterMoodKey = 'filter_mood';

  Database? _db;

  /// 版本迁移日志，供「数据库升级演示」页面展示。
  static final List<String> migrationLogs = <String>[];

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), _dbName);
    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        migrationLogs.add('onCreate：创建版本 $version 的数据库');
        await db.execute('''
          CREATE TABLE drink_records(
            id TEXT PRIMARY KEY,
            tea_name TEXT NOT NULL,
            date TEXT NOT NULL,
            sugar TEXT,
            kcal INTEGER,
            price REAL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_drink_date ON drink_records(date)',
        );
        migrationLogs.add('已建表 drink_records 与日期索引');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        migrationLogs.add('onUpgrade：$oldVersion → $newVersion');
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE drink_records ADD COLUMN note TEXT',
          );
          migrationLogs.add('V2：新增 note 字段');
        }
      },
    );
    return _db!;
  }

  /* ---------------- 饮品记录（sqflite） ---------------- */

  Future<void> insertDrink(DrinkRecord record) async {
    final db = await database;
    await db.insert(
      'drink_records',
      {
        'id': record.id,
        'tea_name': record.teaName,
        'date': record.date,
        'sugar': record.sugar,
        'kcal': record.kcal,
        'price': record.price,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteDrink(String id) async {
    final db = await database;
    await db.delete('drink_records', where: 'id = ?', whereArgs: [id]);
  }

  /// 条件查询：按月份前缀过滤，等价于 SQL 的 WHERE date LIKE '2026-12%'。
  Future<List<DrinkRecord>> queryDrinks({String? month}) async {
    final db = await database;
    final rows = month == null
        ? await db.query('drink_records', orderBy: 'date DESC')
        : await db.query(
            'drink_records',
            where: 'date LIKE ?',
            whereArgs: ['$month%'],
            orderBy: 'date DESC',
          );
    return rows
        .map((e) => DrinkRecord.fromJsonSafe({
              'id': e['id'],
              'teaName': e['tea_name'],
              'date': e['date'],
              'sugar': e['sugar'],
              'kcal': e['kcal'],
              'price': e['price'],
            }))
        .toList();
  }

  /* ---------------- 聊天记录（SharedPreferences） ---------------- */

  Future<List<ChatMessage>> loadChat() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(kChatKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => ChatMessage.fromJsonSafe(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveChat(List<ChatMessage> messages) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      kChatKey,
      jsonEncode(messages.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clearAll() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(kChatKey);
    await sp.remove(kFilterMoodKey);
    await sp.remove(kFavoritesKey);
    await sp.remove(kPostcardsKey);
    final db = await database;
    await db.delete('drink_records');
  }

  /* ---------------- 收藏（SharedPreferences 存 id 列表） ---------------- */

  static const kFavoritesKey = 'favorites';

  Future<List<String>> loadFavorites() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getStringList(kFavoritesKey) ?? <String>[];
  }

  Future<bool> toggleFavorite(String teaId) async {
    final sp = await SharedPreferences.getInstance();
    final list = sp.getStringList(kFavoritesKey) ?? <String>[];
    final added = !list.contains(teaId);
    if (added) {
      list.add(teaId);
    } else {
      list.remove(teaId);
    }
    await sp.setStringList(kFavoritesKey, list);
    return added;
  }

  /* ---------------- 明信片（SharedPreferences 存 JSON 列表） ---------------- */

  static const kPostcardsKey = 'postcards';

  Future<List<Postcard>> loadPostcards() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(kPostcardsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Postcard.fromJsonSafe(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// 新卡片放最前，最多保留 20 张。
  Future<void> savePostcard(Postcard card) async {
    final list = await loadPostcards();
    list.insert(0, card);
    final trimmed = list.take(20).toList();
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      kPostcardsKey,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }
}
