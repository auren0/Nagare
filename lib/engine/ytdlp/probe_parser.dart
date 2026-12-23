import 'dart:convert';
import 'dart:math';

import '../../core/models/media.dart';
import '../../core/utils/title.dart';
import '../download_engine.dart';

/// Parses `yt-dlp -J` output. Subtitles are left out until downloading them is
/// supported.
ProbeResult parseProbe(String url, String output) {
  final Object? json;
  try {
    json = jsonDecode(output);
  } on FormatException {
    throw const EngineException('Unreadable yt-dlp output');
  }
  if (json is! Map<String, dynamic>) {
    throw const EngineException('Unreadable yt-dlp output');
  }
  final uploader = (json['uploader'] ?? json['channel'])?.toString();
  final title = titleFor(
    url,
    title: json['title'],
    id: json['id'],
    uploader: uploader,
    extension: json['ext']?.toString(),
  );

  if (json['_type'] == 'playlist') {
    return PlaylistInfo(
      url: url,
      title: title,
      entries: [
        for (final e in _maps(json['entries']))
          if ((e['webpage_url'] ?? e['url']) case final String entryUrl)
            PlaylistEntry(
              url: entryUrl,
              title: titleFor(entryUrl, title: e['title'], id: e['id']),
            ),
      ],
    );
  }

  final seconds = json['duration'];
  // The smaller side, like yt-dlp's "res" sort, so vertical videos read right.
  final heights = {
    for (final f in _maps(json['formats']))
      if (f['vcodec'] != 'none' && f['ext'] != 'mhtml')
        if ((f['width'], f['height']) case (final num width, final num height))
          min(width, height).toInt(),
  }.toList()..sort((a, b) => b.compareTo(a));

  return MediaInfo(
    url: url,
    title: title,
    uploader: uploader,
    duration: seconds is num
        ? Duration(milliseconds: (seconds * 1000).round())
        : null,
    thumbnailUrl: json['thumbnail'] as String?,
    heights: heights,
  );
}

Iterable<Map<String, dynamic>> _maps(Object? list) =>
    list is List ? list.whereType<Map<String, dynamic>>() : const [];
