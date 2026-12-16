import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Date formatting for Arabic locale
  await initializeDateFormatting('ar', null);

  // Initialize SQLite FFI for both Mobile & Desktop via sqlite3_flutter_libs
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  runApp(const SalaryApp());
}
