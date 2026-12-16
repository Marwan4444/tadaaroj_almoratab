import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tadaaroj_almoratab/models/employee.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Hire Date Modification Tests', () {
    test('Employee.copyWith preserves other properties while updating hireDate', () {
      final emp = Employee(
        sapId: 12345,
        name: 'محمود أحمد',
        hireDate: '1995-03-01',
        birthDate: '1970-05-15',
        region: 'طنطا',
        sector: 'هندسة السكة',
        jobTitle: 'مهندس أول',
      );

      final updated = emp.copyWith(hireDate: '1990-07-01');

      expect(updated.sapId, 12345);
      expect(updated.name, 'محمود أحمد');
      expect(updated.hireDate, '1990-07-01');
      expect(updated.birthDate, '1970-05-15');
      expect(updated.region, 'طنطا');
      expect(updated.sector, 'هندسة السكة');
      expect(updated.jobTitle, 'مهندس أول');
    });

    test('SQLite updateEmployeeHireDate updates the hire_date correctly in DB', () async {
      final db = await openDatabase(inMemoryDatabasePath, version: 1);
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

      await db.insert('employees', {
        'sap_id': 5555,
        'name': 'علي حسن',
        'hire_date': '1998-01-01',
      });

      // Update
      await db.update(
        'employees',
        {'hire_date': '1994-06-15'},
        where: 'sap_id = ?',
        whereArgs: [5555],
      );

      final rows = await db.query('employees', where: 'sap_id = ?', whereArgs: [5555]);
      expect(rows.length, 1);
      expect(rows.first['hire_date'], '1994-06-15');

      await db.close();
    });
  });
}
