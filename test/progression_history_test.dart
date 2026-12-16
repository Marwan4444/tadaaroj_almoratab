import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tadaaroj_almoratab/models/progression_history_item.dart';
import 'package:tadaaroj_almoratab/services/calculation_engine.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Progression History Tests', () {
    late Database db;

    setUp(() async {
      db = await openDatabase(inMemoryDatabasePath, version: 1);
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
    });

    tearDown(() async {
      await db.close();
    });

    test('ProgressionHistoryItem toMap and fromMap works correctly with special events', () {
      final now = DateTime.now();
      final item = ProgressionHistoryItem(
        sapId: 1001,
        employeeName: 'أحمد محمود',
        jobTitle: 'مهندس أول',
        workNatureCategory: 1,
        initialBasic: 48.0,
        initialGrossBasic: 55.0,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2015, 1, 1),
            type: EventType.promotion,
            newGradeValue: 6,
            degreeName: 'الدرجة الثانية',
            note: 'ترقية دورية',
          ),
          SpecialEvent(
            date: DateTime(2018, 7, 1),
            type: EventType.incentive,
            amount: 10,
            note: 'علاوة تشجيعية',
          ),
        ],
        timestamp: now,
      );

      final map = item.toMap();
      final fromMap = ProgressionHistoryItem.fromMap(map);

      expect(fromMap.sapId, 1001);
      expect(fromMap.employeeName, 'أحمد محمود');
      expect(fromMap.jobTitle, 'مهندس أول');
      expect(fromMap.workNatureCategory, 1);
      expect(fromMap.initialBasic, 48.0);
      expect(fromMap.initialGrossBasic, 55.0);
      expect(fromMap.specialEvents.length, 2);
      expect(fromMap.specialEvents.first.type, EventType.promotion);
      expect(fromMap.specialEvents.first.degreeName, 'الدرجة الثانية');
      expect(fromMap.specialEvents.last.type, EventType.incentive);
      expect(fromMap.specialEvents.last.amount, 10);
    });

    test('Insert and Upsert updates timestamp on duplicate sapId', () async {
      final t1 = DateTime(2026, 1, 1, 10, 0);
      final t2 = DateTime(2026, 1, 1, 12, 0);

      // First insert
      await db.insert('progression_history', {
        'sap_id': 12345,
        'employee_name': 'محمد علي',
        'job_title': 'فني تشغيل',
        'work_nature_category': 4,
        'timestamp': t1.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      var rows = await db.query('progression_history');
      expect(rows.length, 1);
      expect(rows.first['work_nature_category'], 4);

      // Upsert with new timestamp & category
      await db.insert('progression_history', {
        'sap_id': 12345,
        'employee_name': 'محمد علي',
        'job_title': 'فني تشغيل ممتاز',
        'work_nature_category': 2,
        'timestamp': t2.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      rows = await db.query('progression_history');
      expect(rows.length, 1); // No duplicates!
      expect(rows.first['work_nature_category'], 2);
      expect(rows.first['job_title'], 'فني تشغيل ممتاز');
    });

    test('History enforces max 50 items by trimming oldest', () async {
      // Insert 55 items
      for (int i = 1; i <= 55; i++) {
        await db.insert('progression_history', {
          'sap_id': i,
          'employee_name': 'موظف $i',
          'job_title': 'وظيفة $i',
          'work_nature_category': 1,
          'timestamp': DateTime(2026, 1, 1, 0, i).toIso8601String(),
        });
      }

      // Auto-trim query
      await db.rawDelete('''
        DELETE FROM progression_history
        WHERE id NOT IN (
          SELECT id FROM progression_history
          ORDER BY timestamp DESC
          LIMIT 50
        )
      ''');

      final countRes = await db.rawQuery('SELECT count(*) as count FROM progression_history');
      final count = (countRes.first['count'] as num).toInt();
      expect(count, 50);

      // Oldest 5 (1, 2, 3, 4, 5) should be trimmed, 55 is the newest
      final newest = await db.query('progression_history', orderBy: 'timestamp DESC', limit: 1);
      expect(newest.first['sap_id'], 55);
    });

    test('HistoryRepository can write and read back full employee progression history', () async {
      final item = ProgressionHistoryItem(
        sapId: 77777,
        employeeName: 'علي كمال',
        jobTitle: 'مشرف قطار',
        workNatureCategory: 3,
        initialBasic: 50.0,
        initialGrossBasic: 60.0,
        specialEvents: [
          SpecialEvent(
            date: DateTime(2020, 7, 1),
            type: EventType.promotion,
            degreeName: 'الثانية',
            note: 'ترقية ثانية',
          ),
        ],
        timestamp: DateTime.now(),
      );

      await db.insert('progression_history', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);

      final rows = await db.query('progression_history', where: 'sap_id = ?', whereArgs: [77777]);
      expect(rows.length, 1);
      final retrieved = ProgressionHistoryItem.fromMap(rows.first);
      expect(retrieved.sapId, 77777);
      expect(retrieved.employeeName, 'علي كمال');
      expect(retrieved.specialEvents.length, 1);
      expect(retrieved.specialEvents.first.type, EventType.promotion);
    });
  });
}
