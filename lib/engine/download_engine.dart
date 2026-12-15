import '../core/models/download.dart';
import '../core/models/media.dart';

class EngineException implements Exception {
  const EngineException(this.message);

  final String message;

  @override
  String toString() => 'EngineException: $message';
}

abstract interface class DownloadEngine {
  Future<void> init();

  /// Throws [EngineException] if the link cannot be read.
  Future<ProbeResult> probe(String url);

  /// The stream ends after [DownloadCompleted], [DownloadFailed] or [cancel].
  Stream<DownloadEvent> download(DownloadRequest request);

  /// Stops the task and keeps partial files, so it can be resumed.
  Future<void> cancel(String taskId);

  /// Deletes the partial files of a task that is not running.
  Future<void> discard(String taskId);

  /// Deletes the partial files of every task not in [keep].
  Future<void> discardAllExcept(Set<String> keep);

  Future<String> version();

  Future<void> update();
}
