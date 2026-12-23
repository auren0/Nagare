import 'dart:convert';

import '../../core/models/media.dart';
import '../../core/utils/source_name.dart';
import '../../core/utils/title.dart';
import '../download_engine.dart';

/// Parses `gallery-dl -J` output: a list of messages, where 3 is a file
/// `[3, url, metadata]` and -1 an error.
ImageSet parseGallery(String url, String output) {
  final Object? json;
  try {
    json = jsonDecode(output);
  } on FormatException {
    throw const EngineException('Unreadable gallery-dl output');
  }
  final files = <(String, Map<String, dynamic>)>[];
  for (final message in json is List ? json : const []) {
    if (message case [3, final String file, final Map<String, dynamic> data]) {
      final extension = '${data['extension']}'.toLowerCase();
      if (file.startsWith('http') && imageExtensions.contains(extension)) {
        files.add((file, data));
      }
    }
  }
  if (files.isEmpty) throw const EngineException('No pictures at this link');

  final (first, data) = files.first;
  final pinner = data['pinner'];
  final uploader = pinner is Map<String, dynamic>
      ? _text(pinner, const ['full_name', 'username'])
      : _text(data, const ['uploader', 'username', 'author']);
  return ImageSet(
    url: url,
    title:
        _text(data, const [
          'title',
          'grid_title',
          'description',
          'seo_alt_text',
          'content',
        ]) ??
        fallbackTitle(
          uploader: uploader,
          source: sourceName(url),
          extension: '${data['extension']}',
        ),
    uploader: uploader,
    thumbnailUrl: first,
    count: files.length,
  );
}

/// The first non-empty string among [keys], as one short line.
String? _text(Map<String, dynamic> data, List<String> keys) {
  for (final key in keys) {
    if (readableTitle(data[key], id: data['id']) case final value?) {
      final line = value.replaceAll(RegExp(r'\s+'), ' ');
      return line.length > 100 ? '${line.substring(0, 100).trim()}…' : line;
    }
  }
  return null;
}
