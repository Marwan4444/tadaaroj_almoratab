import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/employee.dart';
import '../models/bonus_rule.dart';
import '../models/progression_history_item.dart';
import '../core/constants/default_bonus_rules.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    // ملاحظة: sqfliteFfiInit() و databaseFactory تُهيَّأن مرة واحدة فقط في main.dart

    final docsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(join(docsDir.path, 'TadaarojAlmoratab'));
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
    }
    final dbPath = join(dbDir.path, 'salary_system.db');
    final dbFile = File(dbPath);

    // If DB does not exist or is smaller than 1MB (corrupt/empty), copy from asset
    bool shouldCopy = true;
    if (await dbFile.exists()) {
      final fileLength = await dbFile.length();
      if (fileLength > 1000000) {
        shouldCopy = false;
      }
    }

    if (shouldCopy) {
      try {
        final byteData = await rootBundle.load('assets/database/salary_system.db');
        final buffer = byteData.buffer;
        await dbFile.writeAsBytes(
          buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
          flush: true,
        );
      } catch (e) {
        // If asset copy fails (database asset not provided or corrupt),
        // create a clean empty DB with the expected tables and default rules.
        if (await dbFile.exists()) {
          await dbFile.delete();
        }
        final db = await openDatabase(dbPath, version: 1);
        await _createTables(db);
        await _syncDefaultBonusRules(db);
        return db;
      }
    }

    final db = await openDatabase(dbPath, version: 1);
    await _syncDefaultBonusRules(db);
    return db;
  }

  Future<void> _syncDefaultBonusRules(Database db) async {
    try {
      await _createTables(db);
      final defaultRules = getDefaultBonusRules();
      final batch = db.batch();

      for (var rule in defaultRules) {
        batch.insert(
          'bonus_rules',
          rule.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      await batch.commit(noResult: true);
    } catch (_) {}
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS employees (
        sap_id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        hire_date TEXT,
        birth_date TEXT,
        region TEXT,
        sector TEXT,
        job_title TEXT
      );
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_emp_name ON employees(name);');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS bonus_rules (
        year INTEGER NOT NULL,
        name TEXT NOT NULL,
        percentage REAL NOT NULL,
        min_amount REAL NOT NULL,
        max_amount REAL,
        bonus_type TEXT NOT NULL,
        PRIMARY KEY (year, bonus_type)
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS progression_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sap_id INTEGER NOT NULL UNIQUE,
        employee_name TEXT NOT NULL,
        job_title TEXT,
        work_nature_category INTEGER NOT NULL DEFAULT 1,
        initial_basic REAL NOT NULL DEFAULT 40.0,
        initial_gross_basic REAL,
        special_events_json TEXT,
        timestamp TEXT NOT NULL
      );
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_history_timestamp ON progression_history(timestamp DESC);');

    // Safe migrations if table already existed
    try {
      await db.execute('ALTER TABLE progression_history ADD COLUMN initial_basic REAL NOT NULL DEFAULT 40.0;');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE progression_history ADD COLUMN initial_gross_basic REAL;');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE progression_history ADD COLUMN special_events_json TEXT;');
    } catch (_) {}
  }

  // --- Employee Queries ---

  Future<Employee?> getEmployeeBySap(int sapId) async {
    final db = await database;
    final res = await db.query(
      'employees',
      where: 'sap_id = ?',
      whereArgs: [sapId],
      limit: 1,
    );
    if (res.isNotEmpty) {
      return Employee.fromMap(res.first);
    }
    return null;
  }

  Future<List<Employee>> searchEmployeesByName(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) return [];
    final db = await database;
    final res = await db.query(
      'employees',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      limit: limit,
    );
    return res.map((m) => Employee.fromMap(m)).toList();
  }

  Future<int> getEmployeeCount() async {
    final db = await database;
    final res = await db.rawQuery('SELECT count(*) as count FROM employees');
    return (res.first['count'] as num?)?.toInt() ?? 0;
  }

  Future<void> updateEmployeeHireDate(int sapId, String newHireDate) async {
    final db = await database;
    await db.update(
      'employees',
      {'hire_date': newHireDate},
      where: 'sap_id = ?',
      whereArgs: [sapId],
    );
  }

  // --- Bonus Rules Queries (Admin) ---

  Future<List<BonusRule>> getBonusRules() async {
    final db = await database;
    final res = await db.query('bonus_rules', orderBy: 'year ASC');
    return res.map((m) => BonusRule.fromMap(m)).toList();
  }

  Future<void> addBonusRule(BonusRule rule) async {
    final db = await database;
    await db.insert(
      'bonus_rules',
      rule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteBonusRule(int year, [String? bonusType]) async {
    final db = await database;
    if (bonusType != null && bonusType.isNotEmpty) {
      await db.delete(
        'bonus_rules',
        where: 'year = ? AND bonus_type = ?',
        whereArgs: [year, bonusType],
      );
    } else {
      await db.delete(
        'bonus_rules',
        where: 'year = ?',
        whereArgs: [year],
      );
    }
  }

  Future<void> resetBonusRulesToDefaults() async {
    final db = await database;
    await db.delete('bonus_rules');
    final defaultRules = getDefaultBonusRules();
    final batch = db.batch();
    for (var rule in defaultRules) {
      batch.insert(
        'bonus_rules',
        rule.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // --- Progression History Queries ---

  Future<void> insertOrUpdateHistory(ProgressionHistoryItem item) async {
    final db = await database;
    await _createTables(db);

    // Upsert (insert or update on duplicate sap_id)
    await db.insert(
      'progression_history',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Auto-trim: maintain maximum 50 records by deleting older ones
    await db.rawDelete('''
      DELETE FROM progression_history
      WHERE id NOT IN (
        SELECT id FROM progression_history
        ORDER BY timestamp DESC
        LIMIT 50
      )
    ''');
  }

  Future<List<ProgressionHistoryItem>> getHistory({int limit = 50}) async {
    final db = await database;
    await _createTables(db);
    final res = await db.query(
      'progression_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return res.map((m) => ProgressionHistoryItem.fromMap(m)).toList();
  }

  Future<void> deleteHistoryItem(int sapId) async {
    final db = await database;
    await db.delete(
      'progression_history',
      where: 'sap_id = ?',
      whereArgs: [sapId],
    );
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('progression_history');
  }
}
