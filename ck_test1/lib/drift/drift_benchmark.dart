import 'dart:io';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../utils/benchmark_timer.dart';
import 'app_database.dart';
import 'products.dart';

class DriftBenchmark {
  Future<void> runAllTests() async {
    print('--- Drift Benchmark ---');

    await _resetDatabase();
    await testInsertEach();
    await testDeleteEach();
    await _resetDatabase();
    await testInsertBatch();
    await testDeleteBatch();
  }

  Future<void> _resetDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'drift_perf.db');
    final dbFile = File(dbPath);
    if (await dbFile.exists()) {
      await dbFile.delete();
      print('(Drift) Database reset');
    }
  }

  Future<void> testInsertEach() async {
    final db = AppDatabase();
    final timer = BenchmarkTimer(' Drift insert từng bản ghi');
    final products = List.generate(1000, (i) => ProductsCompanion.insert(
      name: 'Product $i',
      price: i.toDouble(),
    ));

    await timer.measure(() async {
      for (final p in products) {
        await db.into(db.products).insert(p);
      }
    });
    await db.close();
  }

  Future<void> testInsertBatch() async {
    final db = AppDatabase();
    final timer = BenchmarkTimer(' Drift insert batch');
    final products = List.generate(1000, (i) => ProductsCompanion.insert(
      name: 'Batch $i',
      price: i.toDouble(),
    ));

    await timer.measure(() async {
      await db.batch((b) {
        b.insertAll(db.products, products);
      });
    });
    await db.close();
  }

  Future<void> testDeleteEach() async {
    final db = AppDatabase();
    final all = await db.select(db.products).get();
    final timer = BenchmarkTimer(' Drift delete từng bản ghi');

    await timer.measure(() async {
      for (final p in all) {
        await (db.delete(db.products)..where((tbl) => tbl.id.equals(p.id))).go();
      }
    });
    await db.close();
  }

  Future<void> testDeleteBatch() async {
    final db = AppDatabase();
    final timer = BenchmarkTimer(' Drift delete batch (all)');
    await timer.measure(() async {
      await db.delete(db.products).go();
    });
    await db.close();
  }
}