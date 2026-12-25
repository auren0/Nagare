import 'dart:async';

import 'package:flutter/services.dart';

import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../download_engine.dart';
import '../platform_actions.dart';
import '../ytdlp/args.dart';
import '../ytdlp/probe_parser.dart';
import '../ytdlp/progress_parser.dart';
import 'android_gallery_dl.dart';
import 'engine.g.dart';

/// youtubedl-android behind a pigeon bridge.
class AndroidDownloadEngine
    implements DownloadEngine, PlatformActions, EngineEvents {
  AndroidDownloadEngine({EngineHostApi? host})
    : _host = host ?? EngineHostApi() {
    EngineEvents.setUp(this);
  }

  final EngineHostApi _host;

  /// Downloads of pictures go to it.
  AndroidGalleryDl? images;
  final _tasks =
      <
        String,
        ({StreamController<DownloadEvent> out, ProgressParser parser})
      >{};

  @override
  Future<void> init() => _call(_host.init);

  @override
  Future<String> version() => _call(_host.version);

  @override
  Future<void> update() => _call(_host.update);

  @override
  Future<ProbeResult> probe(String url) async {
    final output = await _call(() => _host.probe(probeArgs, url));
    return parseProbe(url, output);
  }

  @override
  Future<void> cancelProbe() => _call(_host.cancelProbe);

  @override
  Stream<DownloadEvent> download(DownloadRequest request) {
    if (images case final images? when request.kind == MediaKind.image) {
      return images.download(request);
    }
    final id = request.id;
    late final StreamController<DownloadEvent> controller;
    controller = StreamController<DownloadEvent>(
      onListen: () async {
        try {
          await _host.start(
            id,
            downloadArgs(request),
            request.url,
            request.kind == MediaKind.audio,
          );
        } on PlatformException catch (e) {
          onFailed(id, e.message ?? e.code);
        }
      },
    );
    _tasks[id] = (out: controller, parser: ProgressParser(id));
    return controller.stream;
  }

  @override
  Future<void> cancel(String taskId) async {
    final task = _tasks.remove(taskId);
    // Closing a single-subscription stream completes only after it is consumed.
    unawaited(task?.out.close());
    await images?.cancel(taskId);
    await _call(() => _host.cancel(taskId));
  }

  @override
  Future<void> discard(String taskId) => _call(() => _host.discard(taskId));

  @override
  Future<void> discardAllExcept(Set<String> keep) =>
      _call(() => _host.discardAllExcept(keep.toList()));

  /// Sent when the download begins; until then the task stays queued.
  @override
  void onStarted(String taskId) =>
      _tasks[taskId]?.out.add(StageChanged(taskId, DownloadStage.preparing));

  @override
  void onOutput(String taskId, String line) {
    final task = _tasks[taskId];
    if (task == null) return;
    task.parser.parse(line).forEach(task.out.add);
  }

  @override
  void onDone(String taskId, String uri, int sizeBytes) => _finish(
    taskId,
    DownloadCompleted(taskId, path: uri, sizeBytes: sizeBytes),
  );

  @override
  void onFailed(String taskId, String message) =>
      _finish(taskId, DownloadFailed(taskId, message));

  void _finish(String taskId, DownloadEvent event) {
    final task = _tasks.remove(taskId);
    if (task == null) return;
    task.out.add(event);
    unawaited(task.out.close());
  }

  @override
  Future<bool> importCookies() => _call(_host.importCookies);

  @override
  Future<bool> hasCookies() => _call(_host.hasCookies);

  @override
  Future<void> deleteCookies() => _call(_host.deleteCookies);

  /// The bytes of a published picture.
  Future<Uint8List> readFile(String uri) => _call(() => _host.readFile(uri));

  @override
  Future<bool> deleteFile(String path) => _call(() => _host.deleteFile(path));

  @override
  Future<Set<String>> missingFiles(List<String> paths) async =>
      (await _call(() => _host.missingFiles(paths))).toSet();

  @override
  Future<void> openFile(String path) => _call(() => _host.openFile(path));

  /// Android has no folder to point at; this is its list of downloads.
  @override
  Future<void> showInFolder(String path) => _call(_host.showDownloads);

  @override
  Future<Map<String, int>> systemColors({required bool dark}) =>
      _call(() => _host.systemColors(dark));

  Future<T> _call<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on PlatformException catch (e) {
      throw EngineException(e.message ?? e.code);
    }
  }
}
