import 'dart:io';
import 'package:path/path.dart' as p;
import '../utils/benchmark_timer.dart';
import 'sqlite_helper.dart';

class SQLiteBenchmark {
  final helper = SQLiteHelper();

  Future<void> runAllTests() async {
    print('--- SQLite Benchmark ---');

    await _resetDatabase();
    await testInsertEach();
    await testDeleteEach();
    await _resetDatabase();
    await testInsertBatch();
    await testDeleteBatch();
  }

  Future<void> _resetDatabase() async {
    final dbPath = p.join(Directory.current.path, 'sqlite_perf.db');
    final dbFile = File(dbPath);
    if (await dbFile.exists()) {
      await dbFile.delete();
      print('(SQLite) Database reset');
    }
  }

  Future<void> testInsertEach() async {
    final db = await helper.database;
    final timer = BenchmarkTimer(' SQLite insert từng bản ghi');
    final products = List.generate(1000, (i) => {'name': 'Product $i', 'price': i.toDouble()});

    await timer.measure(() async {
      for (final p in products) {
        await db.insert('products', p);
      }
    });
    await db.close();
  }

  Future<void> testInsertBatch() async {
    final db = await helper.database;
    final timer = BenchmarkTimer(' SQLite insert batch (transaction)');
    final products = List.generate(1000, (i) => {'name': 'Batch $i', 'price': i.toDouble()});

    await timer.measure(() async {
      await db.transaction((txn) async {
        for (final p in products) {
          await txn.insert('products', p);
        }
      });
    });
    await db.close();
  }

  Future<void> testDeleteEach() async {
    final db = await helper.database;
    final all = await db.query('products');
    final timer = BenchmarkTimer(' SQLite delete từng bản ghi');

    await timer.measure(() async {
      for (final p in all) {
        await db.delete('products', where: 'id = ?', whereArgs: [p['id']]);
      }
    });
    await db.close();
  }

  Future<void> testDeleteBatch() async {
    final db = await helper.database;
    final timer = BenchmarkTimer(' SQLite delete batch (all)');
    await timer.measure(() async {
      await db.delete('products');
    });
    await db.close();
  }
}