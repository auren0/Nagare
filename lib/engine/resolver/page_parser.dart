import 'dart:convert';

import 'package:html/parser.dart' as html;

import '../../core/utils/web_url.dart';

/// What the source of a page says about its media.
class PageLinks {
  const PageLinks({required this.media, this.title, this.thumbnail});

  /// Addresses that may be video or sound, the likeliest first.
  final List<String> media;
  final String? title;
  final String? thumbnail;
}

const _extensions = 'm3u8|mpd|mp4|webm|m4v|mov|m4a|mp3';

/// A media file at the end of the path.
final _mediaPath = RegExp('\\.($_extensions)\$', caseSensitive: false);

/// A full address anywhere in the text, such as in an inline script.
final _fullLink = RegExp(
  '(?:https?:)?//[^\\s"\'<>\\\\()]+?\\.(?:$_extensions)'
  '(?:\\?[^\\s"\'<>\\\\]*)?(?=["\'\\s<>\\\\)]|\$)',
  caseSensitive: false,
);

/// A relative address in quotes. Only kinds that hardly name anything else.
final _quotedLink = RegExp(
  '["\']([^"\'\\s<>\\\\]+\\.(?:m3u8|mpd|mp4)(?:\\?[^"\'\\s<>\\\\]*)?)["\']',
  caseSensitive: false,
);

PageLinks parsePage(String source, Uri page) {
  final document = html.parse(source);
  final base = page.resolve(
    document.querySelector('base')?.attributes['href'] ?? '',
  );
  final media = <String>{};

  void add(String? link, {bool named = false}) {
    if (link == null || link.trim().isEmpty) return;
    final Uri url;
    try {
      url = base.resolve(link.trim()).removeFragment();
    } on FormatException {
      return;
    }
    // Some sources are kept only if their name says they are media.
    if (!isWebUri(url) || (named && !_mediaPath.hasMatch(url.path))) return;
    media.add('$url');
  }

  String? meta(String name) => document
      .querySelector('meta[property="$name"], meta[name="$name"]')
      ?.attributes['content'];

  for (final name in const [
    'og:video:secure_url',
    'og:video:url',
    'og:video',
    'og:audio',
    'twitter:player:stream',
  ]) {
    add(meta(name));
  }
  for (final element in document.querySelectorAll(
    'video, audio, video source, audio source',
  )) {
    add(element.attributes['src']);
    add(element.attributes['data-src'], named: true);
  }
  for (final script in document.querySelectorAll(
    'script[type="application/ld+json"]',
  )) {
    try {
      _linkedData(jsonDecode(script.text), add);
    } on FormatException {
      // Broken data says nothing.
    }
  }
  for (final link in document.querySelectorAll('a[href], source[src]')) {
    add(link.attributes['href'] ?? link.attributes['src'], named: true);
  }
  // Scripts write addresses with escapes.
  final text = source
      .replaceAll(r'\/', '/')
      .replaceAll(RegExp(r'\\u002f', caseSensitive: false), '/')
      .replaceAll(r'\u0026', '&')
      .replaceAll('&amp;', '&');
  for (final match in _fullLink.allMatches(text)) {
    add(match[0], named: true);
  }
  for (final match in _quotedLink.allMatches(text)) {
    add(match[1], named: true);
  }

  final title = meta('og:title') ?? document.querySelector('title')?.text;
  final image = meta('og:image');
  final thumbnail = image == null ? null : base.resolve(image);
  return PageLinks(
    media: [...media],
    title: title?.trim(),
    thumbnail: thumbnail != null && isWebUri(thumbnail) ? '$thumbnail' : null,
  );
}

/// `contentUrl` of every VideoObject and AudioObject. Their `embedUrl` is a
/// page, not a file.
void _linkedData(Object? json, void Function(String?) add) {
  if (json is List) {
    for (final item in json) {
      _linkedData(item, add);
    }
  } else if (json is Map) {
    final type = '${json['@type']}';
    if (type.contains('VideoObject') || type.contains('AudioObject')) {
      if (json['contentUrl'] case final String url) add(url);
    }
    for (final value in json.values) {
      _linkedData(value, add);
    }
  }
}
