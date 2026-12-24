import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../screen_controls.dart';
import 'engine.g.dart';

/// See ScreenBridge.kt.
class AndroidScreenControls implements ScreenControls, ScreenEvents {
  AndroidScreenControls({ScreenHostApi? host})
    : _host = host ?? ScreenHostApi() {
    ScreenEvents.setUp(this);
  }

  final ScreenHostApi _host;
  final _inPip = ValueNotifier(false);

  @override
  ValueListenable<bool> get inPip => _inPip;

  @override
  VoidCallback? onPipClosed;

  @override
  Future<double> brightness() => _guard(_host.brightness, 0.5);

  @override
  Future<void> setBrightness(double? value) =>
      _guard(() => _host.setBrightness(value), null);

  @override
  Future<double> volume() => _guard(_host.volume, 0.5);

  @override
  Future<void> setVolume(double value) =>
      _guard(() => _host.setVolume(value), null);

  @override
  Future<void> setPip({required bool allowed, required double aspectRatio}) =>
      _guard(() => _host.setPip(allowed, aspectRatio), null);

  @override
  Future<void> enterPip() => _guard(_host.enterPip, null);

  @override
  void onPipChanged(bool inPip) => _inPip.value = inPip;

  @override
  void onPipDismissed() => onPipClosed?.call();

  /// A gesture must not end in an error because there is no screen to act on.
  Future<T> _guard<T>(Future<T> Function() run, T fallback) async {
    try {
      return await run();
    } on PlatformException catch (_) {
      return fallback;
    }
  }
}
