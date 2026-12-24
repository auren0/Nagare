import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/error_kind.dart';
import '../../engine/background.dart';
import '../add_link/providers.dart';
import 'providers.dart';

/// Carries out what the system asks for: notification buttons and shares.
class BackgroundController implements BackgroundListener {
  BackgroundController(this._container);

  final ProviderContainer _container;

  QueueNotifier get _queue => _container.read(queueProvider.notifier);

  @override
  void onAction(String taskId, NoticeAction action) {
    switch (action) {
      case NoticeAction.pause:
        unawaited(_queue.pause(taskId));
      case NoticeAction.cancel:
        unawaited(_queue.remove(taskId));
      case NoticeAction.resume || NoticeAction.retry:
        _queue.resume(taskId);
    }
  }

  @override
  void onShared(String text) =>
      _container.read(sharedLinkProvider.notifier).set(extractLink(text) ?? '');

  @override
  void onTimeLimit() => unawaited(_queue.pauseAll(reason: timeLimitError));
}
