import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tadaaroj_almoratab/models/bonus_rule.dart';
import 'package:tadaaroj_almoratab/services/engine/form134_calculator.dart';

void main() {
  late Database db;
  late String testDbPath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    testDbPath = p.join(Directory.systemTemp.path, 'test_admin_${DateTime.now().millisecondsSinceEpoch}.db');
    db = await databaseFactory.openDatabase(testDbPath);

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

    // Populate initial default rules with IGNORE
    final defaultRules = Form134Calculator.getDefaultBonusRules();
    final batch = db.batch();
    for (var rule in defaultRules) {
      batch.insert(
        'bonus_rules',
        rule.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  });

  tearDown(() async {
    await db.close();
    final file = File(testDbPath);
    if (await file.exists()) {
      await file.delete();
    }
  });

  test('ConflictAlgorithm.ignore preserves admin edited rules on startup sync', () async {
    // 1. Admin edits 2024 rule
    final editedRule = BonusRule(
      year: 2024,
      name: 'علاوة 2024 معدلة',
      percentage: 0.20,
      minAmount: 200,
      bonusType: 'خاصة',
    );

    await db.insert(
      'bonus_rules',
      editedRule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Verify edited
    var res = await db.query('bonus_rules', where: 'year = ? AND bonus_type = ?', whereArgs: [2024, 'خاصة']);
    expect(res.first['percentage'], equals(0.20));
    expect(res.first['min_amount'], equals(200.0));

    // 2. Simulate startup sync with ignore
    final defaultRules = Form134Calculator.getDefaultBonusRules();
    final batch = db.batch();
    for (var rule in defaultRules) {
      batch.insert(
        'bonus_rules',
        rule.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);

    // 3. Verify that admin edits are PRESERVED and not overwritten
    res = await db.query('bonus_rules', where: 'year = ? AND bonus_type = ?', whereArgs: [2024, 'خاصة']);
    expect(res.first['percentage'], equals(0.20));
    expect(res.first['min_amount'], equals(200.0));
    expect(res.first['name'], equals('علاوة 2024 معدلة'));
  });

  test('Delete with composite key (year + bonus_type) deletes only the target rule', () async {
    // 2017 has both 'خاصة' and 'استثنائية'
    var res = await db.query('bonus_rules', where: 'year = ?', whereArgs: [2017]);
    expect(res.length, equals(2));

    // Delete only 'استثنائية'
    await db.delete(
      'bonus_rules',
      where: 'year = ? AND bonus_type = ?',
      whereArgs: [2017, 'استثنائية'],
    );

    // Verify that 'خاصة' is still intact
    res = await db.query('bonus_rules', where: 'year = ?', whereArgs: [2017]);
    expect(res.length, equals(1));
    expect(res.first['bonus_type'], equals('خاصة'));
  });

  test('Reset to defaults restores original rules', () async {
    // Delete some rules and edit others
    await db.delete('bonus_rules', where: 'year = ?', whereArgs: [2024]);
    await db.delete('bonus_rules', where: 'year = ?', whereArgs: [2025]);

    var countRes = await db.rawQuery('SELECT count(*) as count FROM bonus_rules');
    final countBefore = countRes.first['count'] as int;

    // Perform reset to defaults
    await db.delete('bonus_rules');
    final defaultRules = Form134Calculator.getDefaultBonusRules();
    final batch = db.batch();
    for (var rule in defaultRules) {
      batch.insert(
        'bonus_rules',
        rule.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);

    countRes = await db.rawQuery('SELECT count(*) as count FROM bonus_rules');
    final countAfter = countRes.first['count'] as int;

    expect(countAfter, greaterThan(countBefore));
    expect(countAfter, equals(defaultRules.length));
  });
}
