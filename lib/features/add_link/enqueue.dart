import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../../core/utils/file_name.dart';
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
        referer: result.referer,
        // A bare media address has no title of its own.
        fileName: result.referer == null ? null : result.title,
      ),
    ],
    FileInfo() => [_fileRequest('$stamp-0', result)],
    PageMedia(:final items, :final thumbnailUrl) => [
      for (final (i, item) in items.indexed)
        // Streams are put together by yt-dlp, which also takes the sound out
        // of a video. Everything else is fetched as it is.
        if (item.isStream ||
            (kind == MediaKind.audio &&
                kindForName(item.name) == MediaKind.video))
          DownloadRequest(
            id: '$stamp-$i',
            url: item.url,
            title: stemOf(item.name),
            fileName: stemOf(item.name),
            referer: result.url,
            thumbnailUrl: thumbnailUrl,
            kind: kind,
            maxHeight: video ? maxHeight : null,
          )
        else
          _fileRequest(
            '$stamp-$i',
            FileInfo(
              url: item.url,
              title: item.name,
              size: item.size,
              contentType: item.contentType,
              referer: result.url,
            ),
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
          referer: entry.referer,
          fileName: entry.referer == null ? null : entry.title,
          kind: kind,
          maxHeight: video ? maxHeight : null,
        ),
    ],
  };
  requests.forEach(ref.read(queueProvider.notifier).add);
}

/// A plain file, fetched as it is. Its name says what the library calls it.
DownloadRequest _fileRequest(String id, FileInfo file) {
  final kind = kindForName(file.name, contentType: file.contentType);
  return DownloadRequest(
    id: id,
    url: file.url,
    title: kind == MediaKind.file ? file.name : stemOf(file.name),
    fileName: file.name,
    direct: true,
    referer: file.referer,
    kind: kind,
    // A picture is its own preview while it loads.
    thumbnailUrl: kind == MediaKind.image ? file.url : null,
  );
}
