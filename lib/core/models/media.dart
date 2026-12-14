enum MediaKind { video, audio }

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
  });

  final String? uploader;
  final Duration? duration;
  final String? thumbnailUrl;

  /// Available video heights, best first.
  final List<int> heights;
  final List<SubtitleTrack> subtitles;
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
  const PlaylistEntry({required this.url, required this.title});

  final String url;
  final String title;
}
