import 'dart:convert';
import 'dart:math';

import '../../core/models/media.dart';
import '../../core/utils/title.dart';
import '../../core/utils/web_url.dart';
import '../download_engine.dart';

/// Parses `yt-dlp -J` output.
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
    return _playlist(url, title, json);
  }

  return MediaInfo(
    url: url,
    title: title,
    uploader: uploader,
    duration: _duration(json['duration']),
    thumbnailUrl: json['thumbnail'] as String?,
    heights: _heights(json),
    subtitles: parseSubtitles(json),
    directExtension: json['direct'] == true ? '${json['ext']}' : null,
  );
}

/// A playlist, or the videos the generic extractor found on one page. Those
/// have the page as their address, so each is taken by its own media address.
ProbeResult _playlist(String url, String title, Map<String, dynamic> json) {
  final page = json['webpage_url']?.toString() ?? url;
  final entries = <String, PlaylistEntry>{};
  Map<String, dynamic>? found;
  for (final e in _maps(json['entries'])) {
    var entryUrl = e['webpage_url'] ?? e['url'];
    String? referer;
    if (entryUrl == page && e['_type'] != 'url') {
      entryUrl = _mediaUrl(e);
      referer = page;
    }
    if (entryUrl is! String || (referer != null && !isWebLink(entryUrl))) {
      continue;
    }
    if (referer != null) found = e;
    // The same file twice on a page is one video.
    entries.putIfAbsent(
      entryUrl,
      () => PlaylistEntry(
        url: entryUrl as String,
        title: titleFor(entryUrl, title: e['title'], id: e['id']),
        uploader: (e['uploader'] ?? e['channel'])?.toString(),
        duration: _duration(e['duration']),
        // The last thumbnail is the largest.
        thumbnailUrl:
            e['thumbnail']?.toString() ??
            _maps(e['thumbnails']).lastOrNull?['url']?.toString(),
        referer: referer,
      ),
    );
  }
  if (found != null && entries.length == 1) {
    final only = entries.values.single;
    return MediaInfo(
      url: only.url,
      title: title,
      uploader: only.uploader,
      duration: only.duration,
      thumbnailUrl: only.thumbnailUrl,
      heights: _heights(found),
      referer: only.referer,
    );
  }
  return PlaylistInfo(url: url, title: title, entries: [...entries.values]);
}

/// The manifest, if there is one: it has every quality and the sound.
Object? _mediaUrl(Map<String, dynamic> entry) =>
    entry['manifest_url'] ??
    _maps(entry['formats']).lastOrNull?['manifest_url'] ??
    entry['url'];

/// The smaller side, like yt-dlp's "res" sort, so vertical videos read right.
List<int> _heights(Map<String, dynamic> json) => {
  for (final f in _maps(json['formats']))
    if (f['vcodec'] != 'none' && f['ext'] != 'mhtml')
      if ((f['width'], f['height']) case (final num width, final num height))
        min(width, height).toInt(),
}.toList()..sort((a, b) => b.compareTo(a));

Duration? _duration(Object? seconds) =>
    seconds is num ? Duration(milliseconds: (seconds * 1000).round()) : null;

/// Codes go into `--sub-langs`, where a leading `-` would mean "all but".
final _code = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]*$');

/// Uploaded subtitles, then the automatic ones in the language spoken. The
/// machine translations (YouTube offers about 150) are left out: they are often
/// refused and would bury the rest.
List<SubtitleTrack> parseSubtitles(Map<String, dynamic> json) {
  final tracks = <String, SubtitleTrack>{};
  void add(Object? map, {required bool auto, bool Function(String)? only}) {
    if (map is! Map<String, dynamic>) return;
    for (final MapEntry(key: code, value: formats) in map.entries) {
      // YouTube lists the chat of a stream as a subtitle.
      if (code == 'live_chat' || !_code.hasMatch(code)) continue;
      if (only != null && !only(code)) continue;
      final name = _maps(formats).map((f) => f['name']).nonNulls.firstOrNull;
      tracks.putIfAbsent(
        code,
        () => SubtitleTrack(
          code: code,
          // "(auto)" is added by the sheet.
          name: name?.toString().replaceFirst(' (Original)', '') ?? code,
          auto: auto,
        ),
      );
    }
  }

  add(json['subtitles'], auto: false);
  final language = json['language'];
  final captions = json['automatic_captions'];
  final original =
      captions is Map && captions.keys.any((k) => '$k'.endsWith('-orig'));
  add(
    captions,
    auto: true,
    only: (code) => original ? code.endsWith('-orig') : code == language,
  );
  return tracks.values.toList();
}

Iterable<Map<String, dynamic>> _maps(Object? list) =>
    list is List ? list.whereType<Map<String, dynamic>>() : const [];
