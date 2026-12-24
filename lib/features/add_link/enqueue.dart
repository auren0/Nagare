import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../queue/providers.dart';

/// Puts a probed link, or every playlist entry, into the queue.
void enqueue(
  WidgetRef ref,
  ProbeResult result, {
  required MediaKind kind,
  int? maxHeight,
  List<String> subtitles = const [],
}) {
  final video = kind == MediaKind.video;
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final requests = switch (result) {
    MediaInfo() => [
      DownloadRequest(
        id: '$stamp-0',
        url: result.url,
        title: result.title,
        uploader: result.uploader,
        duration: result.duration,
        thumbnailUrl: result.thumbnailUrl,
        kind: kind,
        maxHeight: video ? maxHeight : null,
        subtitles: video ? subtitles : const [],
      ),
    ],
    ImageSet(:final uploader, :final thumbnailUrl) => [
      DownloadRequest(
        id: '$stamp-0',
        url: result.url,
        title: result.title,
        uploader: uploader,
        thumbnailUrl: thumbnailUrl,
        kind: MediaKind.image,
      ),
    ],
    PlaylistInfo(:final entries) => [
      for (final (i, entry) in entries.indexed)
        DownloadRequest(
          id: '$stamp-$i',
          url: entry.url,
          title: entry.title,
          uploader: entry.uploader,
          duration: entry.duration,
          thumbnailUrl: entry.thumbnailUrl,
          playlistId: '$stamp',
          playlistTitle: result.title,
          kind: kind,
          maxHeight: video ? maxHeight : null,
        ),
    ],
  };
  requests.forEach(ref.read(queueProvider.notifier).add);
}
