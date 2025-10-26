import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

class SQLiteHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    sqfliteFfiInit();
    final dbPath = p.join(Directory.current.path, 'sqlite_perf.db');
    _db = await databaseFactoryFfi.openDatabase(dbPath);
    await _createTable(_db!);
    return _db!;
  }

  Future<void> _createTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        price REAL
      )
    ''');
  }

  /// Gọi cái này khi reset DB để tránh lỗi database_closed
  static void resetInstance() {
    _db = null;
  }
}