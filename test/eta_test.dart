import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/utils/eta.dart';

void main() {
  final start = DateTime(2026);
  DateTime at(num seconds) =>
      start.add(Duration(milliseconds: (seconds * 1000).round()));

  /// Feeds one value a second with [speed] (fraction per second).
  List<Duration?> run(
    EtaEstimator eta,
    int seconds,
    double Function(int) speed, {
    int from = 0,
    double done = 0,
  }) => [
    for (var s = from; s <= from + seconds; s++)
      eta.add(done += speed(s), at(s)),
  ];

  test('says nothing until the speed was watched for a while', () {
    final seen = run(EtaEstimator(), 8, (_) => 0.002);
    expect(seen.take(5), everyElement(isNull));
    expect(seen.last, const Duration(minutes: 8));
  });

  test('a jumping speed does not make the answer jump', () {
    final seen = run(
      EtaEstimator(),
      60,
      (s) => s.isEven ? 0.001 : 0.003,
    ).skip(15).toList();
    // It only counts down, never back and forth.
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i]!, lessThanOrEqualTo(seen[i - 1]!));
    }
    expect(seen.toSet().length, lessThanOrEqualTo(4));
  });

  test('the end is "less than a minute"', () {
    expect(run(EtaEstimator(), 10, (_) => 0.02).last, EtaEstimator.underMinute);
  });

  test('a pause or a long stall starts over', () {
    final eta = EtaEstimator();
    run(eta, 10, (_) => 0.002);
    expect(eta.add(0.03, at(100)), isNull);
    expect(eta.add(0.032, at(101)), isNull);
  });

  test('a file that was already there is not a speed', () {
    final eta = EtaEstimator();
    eta.add(0, at(0));
    expect(eta.add(0.7, at(0.2)), isNull);
    final seen = run(eta, 8, (_) => 0.001, from: 1, done: 0.7);
    expect(seen.last, const Duration(minutes: 5));
  });

  test('no progress, no estimate', () {
    expect(run(EtaEstimator(), 10, (_) => 0), everyElement(isNull));
  });
}
