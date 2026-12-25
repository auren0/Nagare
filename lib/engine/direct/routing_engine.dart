import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../download_engine.dart';
import 'file_downloader.dart';

/// Sends plain files to our own downloader and everything else to [media].
class RoutingEngine implements DownloadEngine {
  RoutingEngine(this.media, this.files);

  final DownloadEngine media;
  final FileDownloader files;

  @override
  Stream<DownloadEvent> download(DownloadRequest request) =>
      request.direct ? files.download(request) : media.download(request);

  @override
  Future<void> cancel(String taskId) async {
    if (!await files.cancel(taskId)) await media.cancel(taskId);
  }

  // Direct downloads keep their partial files in the engine's work folders.
  @override
  Future<void> discard(String taskId) => media.discard(taskId);

  @override
  Future<void> discardAllExcept(Set<String> keep) =>
      media.discardAllExcept(keep);

  @override
  Future<void> init() => media.init();

  @override
  Future<ProbeResult> probe(String url) => media.probe(url);

  @override
  Future<void> cancelProbe() => media.cancelProbe();

  @override
  Future<String> version() => media.version();

  @override
  Future<void> update() => media.update();
}
