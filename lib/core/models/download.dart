import '../utils/file_name.dart';
import 'media.dart';

class DownloadRequest {
  const DownloadRequest({
    required this.id,
    required this.url,
    required this.title,
    this.kind = MediaKind.video,
    this.maxHeight,
    this.subtitles = const [],
    this.uploader,
    this.duration,
    this.thumbnailUrl,
    this.playlistId,
    this.playlistTitle,
    this.referer,
    this.fileName,
    this.direct = false,
  });

  /// The page the link was found on, sent along as `Referer`.
  final String? referer;

  /// The name to save as; null leaves it to yt-dlp.
  final String? fileName;

  /// Fetched as a plain file, not through yt-dlp.
  final bool direct;

  /// The site the download comes from, to name its source.
  String get page => referer ?? url;

  /// The extension of a direct download, such as "pdf"; null if there is none.
  String? get fileExtension {
    final suffix = direct ? extensionSuffix(fileName ?? '') : '';
    return suffix.isEmpty ? null : suffix.substring(1).toLowerCase();
  }

  final String id;
  final String url;
  final String title;
  final MediaKind kind;

  /// Null means best available.
  final int? maxHeight;
  final List<String> subtitles;

  /// Shown in the lists; not passed to the engine.
  final String? uploader;
  final Duration? duration;
  final String? thumbnailUrl;

  /// Set for the entries of one playlist, to show them together.
  final String? playlistId;
  final String? playlistTitle;
}

enum DownloadStage { preparing, downloading, processing }

sealed class DownloadEvent {
  const DownloadEvent(this.taskId);

  final String taskId;
}

class StageChanged extends DownloadEvent {
  const StageChanged(super.taskId, this.stage);

  final DownloadStage stage;
}

class ProgressChanged extends DownloadEvent {
  const ProgressChanged(super.taskId, this.fraction);

  /// 0..1
  final double fraction;
}

/// What yt-dlp chose to download.
class MediaFound extends DownloadEvent {
  const MediaFound(super.taskId, {this.resolution, this.format});

  /// The smaller side of the video in pixels.
  final int? resolution;

  /// File extension, for example "mp4".
  final String? format;
}

class DownloadCompleted extends DownloadEvent {
  const DownloadCompleted(
    super.taskId, {
    required this.path,
    this.sizeBytes,
    this.more = const [],
  });

  final String path;
  final int? sizeBytes;

  /// The other files of a link with several pictures.
  final List<({String path, int sizeBytes})> more;
}

class DownloadFailed extends DownloadEvent {
  const DownloadFailed(super.taskId, this.message);

  final String message;
}

enum TaskStatus { queued, running, processing, paused, done, failed }

class DownloadTask {
  const DownloadTask({
    required this.request,
    this.status = TaskStatus.queued,
    this.progress = 0,
    this.error,
    this.path,
    this.retried = false,
    this.resolution,
    this.format,
    this.eta,
  });

  final DownloadRequest request;
  final TaskStatus status;
  final double progress;
  final String? error;

  /// Where the finished file is.
  final String? path;

  /// The one automatic retry has been used. Not persisted.
  final bool retried;

  /// See [MediaFound]. Kept with the finished file, not with the queue.
  final int? resolution;
  final String? format;

  /// Time left while running. Null until the speed is steady. Not persisted.
  final Duration? eta;

  String get id => request.id;

  bool get isActive =>
      status == TaskStatus.queued ||
      status == TaskStatus.running ||
      status == TaskStatus.processing;

  DownloadTask copyWith({
    TaskStatus? status,
    double? progress,
    String? error,
    String? path,
    bool? retried,
    int? resolution,
    String? format,
    Duration? Function()? eta,
  }) => DownloadTask(
    request: request,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    error: error,
    path: path ?? this.path,
    retried: retried ?? this.retried,
    resolution: resolution ?? this.resolution,
    format: format ?? this.format,
    eta: (status ?? this.status) != TaskStatus.running
        ? null
        : (eta == null ? this.eta : eta()),
  );
}
