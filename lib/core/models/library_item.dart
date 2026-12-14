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
  });

  final String id;
  final String title;
  final MediaKind kind;
  final DateTime addedAt;
  final String? uploader;
  final Duration? duration;
  final int? sizeBytes;
  final String? path;
}
