import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tadaaroj_almoratab/core/constants/default_bonus_rules.dart';
import 'package:tadaaroj_almoratab/models/bonus_rule.dart';
import 'package:tadaaroj_almoratab/models/employee.dart';
import 'package:tadaaroj_almoratab/services/calculation_engine.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late Database db;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tadaaroj_db_test_');
    final dbPath = p.join(tempDir.path, 'test_salary.db');
    db = await databaseFactory.openDatabase(dbPath);

    await db.execute('''
      CREATE TABLE employees (
        sap_id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        hire_date TEXT,
        birth_date TEXT,
        region TEXT,
        sector TEXT,
        job_title TEXT
      );
    ''');
    await db.execute('''
      CREATE TABLE bonus_rules (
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
      CREATE TABLE progression_history (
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

    await db.insert('employees', {
      'sap_id': 1001,
      'name': 'موظف تجريبي',
      'hire_date': '1995-07-01',
      'birth_date': '1970-01-01',
      'region': 'منطقة تجريبية',
      'sector': 'قطاع تجريبي',
      'job_title': 'وظيفة تجريبية',
    });

    final batch = db.batch();
    for (final rule in getDefaultBonusRules()) {
      batch.insert(
        'bonus_rules',
        rule.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('SQLite schema round-trip for employee and bonus rules', () async {
    final countRes =
        await db.rawQuery('SELECT count(*) as count FROM employees');
    expect((countRes.first['count'] as num).toInt(), 1);

    final empRes = await db.query(
      'employees',
      where: 'sap_id = ?',
      whereArgs: [1001],
    );
    expect(empRes, hasLength(1));
    final emp = Employee.fromMap(empRes.first);
    expect(emp.sapId, 1001);
    expect(emp.name, 'موظف تجريبي');
    expect(emp.parsedHireDate, DateTime(1995, 7, 1));

    final rulesRes = await db.query('bonus_rules', orderBy: 'year ASC');
    final bonusRules = rulesRes.map((m) => BonusRule.fromMap(m)).toList();
    expect(bonusRules, isNotEmpty);
    expect(bonusRules.length, getDefaultBonusRules().length);
  });

  test('Calculation engine runs with a synthetic employee and DB rules',
      () async {
    final empRes = await db.query('employees', limit: 1);
    final emp = Employee.fromMap(empRes.first);
    final rulesRes = await db.query('bonus_rules', orderBy: 'year ASC');
    final bonusRules = rulesRes.map((m) => BonusRule.fromMap(m)).toList();

    final engine = SalaryCalculationEngine(bonusRules: bonusRules);
    final result = engine.calculate(
      hireDate: emp.parsedHireDate!,
      initialBasic: 40,
      workNatureCategory: 3,
      lastYear: 2026,
    );

    expect(result.progressionEntries, isNotEmpty);
    expect(result.form134.bareBasic, greaterThan(0));
  });
}
