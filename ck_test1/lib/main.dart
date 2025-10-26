import 'drift/drift_benchmark.dart';
import 'sqlite/sqlite_benchmark.dart';

Future<void> main() async {
  await DriftBenchmark().runAllTests();
  await SQLiteBenchmark().runAllTests();
}