import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone's screen: brightness, media volume and picture-in-picture.
abstract interface class ScreenControls {
  /// The app is shown in the small window right now.
  ValueListenable<bool> get inPip;

  /// The small window was closed.
  set onPipClosed(VoidCallback? callback);

  /// 0..1
  Future<double> brightness();

  /// For the app's window only; null gives it back to the system.
  Future<void> setBrightness(double? value);

  /// The system's media volume, 0..1.
  Future<double> volume();

  Future<void> setVolume(double value);

  /// While allowed, leaving the app shrinks it into a small window.
  Future<void> setPip({required bool allowed, required double aspectRatio});

  Future<void> enterPip();
}

/// Null where the system has none of this (desktop, tests).
final screenControlsProvider = Provider<ScreenControls?>((ref) => null);
