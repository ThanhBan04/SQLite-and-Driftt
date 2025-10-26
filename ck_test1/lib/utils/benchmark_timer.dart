import 'dart:async';

class BenchmarkTimer {
  final String label;

  BenchmarkTimer(this.label);

  Future<void> measure(FutureOr<void> Function() fn) async {
    final stopwatch = Stopwatch()..start();
    await fn();
    stopwatch.stop();
    print(' $label: ${stopwatch.elapsedMilliseconds} ms');
  }
}