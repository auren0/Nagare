import 'media.dart';

class LibraryItem {
  const LibraryItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.addedAt,
    this.uploader,
    this.duration,
    this.sizeBytes,
    this.path,
    this.thumbnailUrl,
    this.source,
    this.resolution,
    this.format,
    this.renamed = false,
  });

  final String id;
  final String title;
  final MediaKind kind;
  final DateTime addedAt;
  final String? uploader;
  final Duration? duration;
  final int? sizeBytes;
  final String? path;
  final String? thumbnailUrl;

  /// Site name used by the filter chips.
  final String? source;

  /// The smaller side of the video in pixels.
  final int? resolution;

  /// File extension, for example "mp4".
  final String? format;

  /// The user typed the title.
  final bool renamed;

  LibraryItem renamedTo(String title) => LibraryItem(
    id: id,
    title: title,
    kind: kind,
    addedAt: addedAt,
    uploader: uploader,
    duration: duration,
    sizeBytes: sizeBytes,
    path: path,
    thumbnailUrl: thumbnailUrl,
    source: source,
    resolution: resolution,
    format: format,
    renamed: true,
  );
}
