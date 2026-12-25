enum MediaKind { video, audio, image, file }

/// The picture formats the built-in viewer shows.
const imageExtensions = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'};

const videoExtensions = {
  'mp4',
  'm4v',
  'mkv',
  'webm',
  'mov',
  'avi',
  'flv',
  'ts',
  'wmv',
  '3gp',
  'ogv', //
};

const audioExtensions = {
  'mp3', 'm4a', 'aac', 'ogg', 'oga', 'opus', 'wav', 'flac', 'wma', //
};

String extensionOf(String path) => path.split('.').last.toLowerCase();

bool isImagePath(String path) => imageExtensions.contains(extensionOf(path));

/// How the library treats a downloaded file with this name.
MediaKind kindForName(String name, {String? contentType}) {
  final extension = extensionOf(name);
  // ".ts" is a video stream or a piece of source code; only the server knows.
  if (extension == 'ts' && !(contentType?.startsWith('video/') ?? false)) {
    return MediaKind.file;
  }
  if (!name.contains('.')) return MediaKind.file;
  if (imageExtensions.contains(extension)) return MediaKind.image;
  if (videoExtensions.contains(extension)) return MediaKind.video;
  if (audioExtensions.contains(extension)) return MediaKind.audio;
  return MediaKind.file;
}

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

/// A file behind the link; [title] is the name it will be saved as.
class FileInfo extends ProbeResult {
  const FileInfo({
    required super.url,
    required super.title,
    this.size,
    this.contentType,
    this.referer,
  });

  /// In bytes; null if the server does not say.
  final int? size;
  final String? contentType;
  final String? referer;

  String get name => title;
}

/// One video or sound found in the source of a page.
class FoundMedia {
  const FoundMedia({
    required this.url,
    required this.name,
    this.isStream = false,
    this.contentType,
    this.size,
  });

  final String url;

  /// The file name it would be saved as.
  final String name;

  /// An HLS or DASH manifest, which yt-dlp puts together.
  final bool isStream;
  final String? contentType;
  final int? size;
}

/// What a scan of the page found, for the user to choose from. [url] is the
/// page.
class PageMedia extends ProbeResult {
  const PageMedia({
    required super.url,
    required super.title,
    required this.items,
    this.thumbnailUrl,
  });

  final List<FoundMedia> items;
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
