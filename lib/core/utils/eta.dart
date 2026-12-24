import 'dart:math' as math;

/// Time left, from a smoothed speed of the done fraction. Answers in whole
/// steps (under a minute, minutes, five minutes from an hour on) and holds a
/// step until the estimate has clearly left it, so that it does not flicker.
class EtaEstimator {
  /// Nothing is said before this much was watched.
  static const warmUp = Duration(seconds: 5);

  /// Shown as "less than a minute".
  static const underMinute = Duration(seconds: 30);

  /// Older speeds fade out over about this many seconds.
  static const _smoothing = 8.0;

  DateTime? _from;
  DateTime? _last;
  double _fraction = 0;
  double _start = 0;

  /// Fraction per second.
  double? _speed;
  Duration? _shown;

  void reset() {
    _from = null;
    _speed = null;
    _shown = null;
  }

  /// [fraction] (0..1) was reached at [now]. Null while there is no estimate.
  Duration? add(double fraction, DateTime now) {
    final last = _last;
    // A pause, a stall or a file that was already there is not a speed.
    if (_from == null ||
        fraction < _fraction ||
        now.difference(last!) > const Duration(seconds: 30) ||
        (fraction - _fraction > 0.25 &&
            now.difference(last) < const Duration(seconds: 1))) {
      reset();
      _from = _last = now;
      _fraction = _start = fraction;
      return null;
    }
    final seconds = now.difference(last).inMilliseconds / 1000;
    if (seconds < 1) return _shown;
    final speed = (fraction - _fraction) / seconds;
    final weight = 1 - math.exp(-seconds / _smoothing);
    // At first the average of everything seen: one sample says little.
    final watched = now.difference(_from!);
    _speed = watched <= warmUp
        ? (fraction - _start) / (watched.inMilliseconds / 1000)
        : _speed! + weight * (speed - _speed!);
    _last = now;
    _fraction = fraction;
    if (watched < warmUp || _speed! <= 0 || fraction >= 1) {
      return _shown = null;
    }
    return _shown = _step((1 - fraction) / _speed!);
  }

  Duration _step(double seconds) {
    if (seconds > 24 * 3600) seconds = 24 * 3600;
    final shown = _shown?.inSeconds;
    if (shown != null) {
      final size = shown >= 3600 ? 300 : 60;
      // Going back up takes more than counting down.
      final off = seconds - shown;
      final held = shown < 60
          ? seconds < 80
          : off > -0.7 * size && off < 1.2 * size;
      if (held) return _shown!;
    }
    if (seconds < 50) return underMinute;
    final minutes = seconds < 3600
        ? math.max(1, (seconds / 60).round())
        : (seconds / 300).round() * 5;
    return Duration(minutes: minutes);
  }
}
