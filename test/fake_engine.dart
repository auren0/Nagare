import 'dart:async';

import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/engine/download_engine.dart';

/// In-memory engine with made-up data.
/// A link containing "list" is a playlist, one containing "fail" fails and one
/// containing "picture" has no video. A picture download gives two files.
class FakeDownloadEngine implements DownloadEngine {
  FakeDownloadEngine({this.tick = const Duration(milliseconds: 250)});

  final Duration tick;
  final _running = <String, StreamController<DownloadEvent>>{};
  final _progress = <String, int>{};

  static const _steps = 20;

  @override
  Future<void> init() async {}

  @override
  Future<void> cancelProbe() async {}

  @override
  Future<ProbeResult> probe(String url) async {
    await Future<void>.delayed(tick);
    if (url.contains('fail')) throw const EngineException('Fake failure');
    if (url.contains('picture')) {
      throw const EngineException('No video formats found!');
    }
    if (url.contains('list')) {
      return PlaylistInfo(
        url: url,
        title: 'Sample playlist',
        entries: [
          for (var i = 1; i <= 3; i++)
            PlaylistEntry(url: '$url#$i', title: 'Sample track $i'),
        ],
      );
    }
    return MediaInfo(
      url: url,
      title: 'Sample video',
      uploader: 'Sample channel',
      duration: const Duration(minutes: 4, seconds: 12),
      heights: const [2160, 1080, 720, 480],
      subtitles: const [
        SubtitleTrack(code: 'en', name: 'English'),
        SubtitleTrack(code: 'de', name: 'Deutsch'),
      ],
    );
  }

  @override
  Stream<DownloadEvent> download(DownloadRequest request) {
    final id = request.id;
    Timer? timer;
    late final StreamController<DownloadEvent> controller;
    void stop() => timer?.cancel();
    controller = StreamController<DownloadEvent>(
      onListen: () {
        controller.add(StageChanged(id, DownloadStage.downloading));
        final video = request.kind == MediaKind.video;
        final image = request.kind == MediaKind.image;
        if (!image) {
          controller.add(
            MediaFound(
              id,
              resolution: video ? request.maxHeight ?? 1080 : null,
              format: video ? 'mp4' : 'm4a',
            ),
          );
        }
        timer = Timer.periodic(tick, (_) {
          final step = (_progress[id] ?? 0) + 1;
          _progress[id] = step;
          controller.add(ProgressChanged(id, step / _steps));
          if (step < _steps) return;
          stop();
          _progress.remove(id);
          _running.remove(id);
          controller
            ..add(
              DownloadCompleted(
                id,
                path: image ? 'fake/$id.jpg' : 'fake/$id',
                sizeBytes: 48 * 1024 * 1024,
                more: [if (image) (path: 'fake/$id-2.gif', sizeBytes: 1024)],
              ),
            )
            ..close();
        });
      },
      onCancel: stop,
    );
    _running[id] = controller;
    return controller.stream;
  }

  @override
  Future<void> cancel(String taskId) async {
    final controller = _running.remove(taskId);
    // Closing a single-subscription stream completes only after it is consumed.
    unawaited(controller?.close());
  }

  @override
  Future<void> discard(String taskId) async => _progress.remove(taskId);

  @override
  Future<void> discardAllExcept(Set<String> keep) async {}

  @override
  Future<String> version() async => 'fake';

  @override
  Future<void> update() async {}
}
