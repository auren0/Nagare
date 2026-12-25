enum MediaKind { video, audio, image }

/// The picture formats the built-in viewer shows.
const imageExtensions = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'};

const videoExtensions = {
  'mp4', 'm4v', 'mkv', 'webm', 'mov', 'avi', 'flv', 'ts', 'wmv', '3gp', 'ogv', //
};

const audioExtensions = {
  'mp3', 'm4a', 'aac', 'ogg', 'oga', 'opus', 'wav', 'flac', 'wma', //
};

String extensionOf(String path) => path.split('.').last.toLowerCase();

bool isImagePath(String path) => imageExtensions.contains(extensionOf(path));

class SubtitleTrack {
  const SubtitleTrack({
    required this.code,
    required this.name,
    this.auto = false,
  });

  final String code;
  final String name;
  final bool auto;
}

/// Result of probing a link: a single item or a playlist.
sealed class ProbeResult {
  const ProbeResult({required this.url, required this.title});

  final String url;
  final String title;
}

class MediaInfo extends ProbeResult {
  const MediaInfo({
    required super.url,
    required super.title,
    this.uploader,
    this.duration,
    this.thumbnailUrl,
    this.heights = const [],
    this.subtitles = const [],
    this.directExtension,
    this.referer,
  });

  /// Set when the link is the file itself and not a page about it.
  final String? directExtension;

  /// The page [url] was found on; servers may ask for it.
  final String? referer;

  final String? uploader;
  final Duration? duration;
  final String? thumbnailUrl;

  /// Available video heights, best first.
  final List<int> heights;
  final List<SubtitleTrack> subtitles;
}

/// Pictures behind a link: one, or a few such as a carousel.
class ImageSet extends ProbeResult {
  const ImageSet({
    required super.url,
    required super.title,
    required this.count,
    this.uploader,
    this.thumbnailUrl,
  });

  final int count;
  final String? uploader;
  final String? thumbnailUrl;
}

class PlaylistInfo extends ProbeResult {
  const PlaylistInfo({
    required super.url,
    required super.title,
    required this.entries,
  });

  final List<PlaylistEntry> entries;
}

class PlaylistEntry {
  const PlaylistEntry({
    required this.url,
    required this.title,
    this.uploader,
    this.duration,
    this.thumbnailUrl,
    this.referer,
  });

  final String url;
  final String title;
  final String? uploader;
  final Duration? duration;
  final String? thumbnailUrl;

  /// The page [url] was found on.
  final String? referer;
}
