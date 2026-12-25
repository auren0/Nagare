import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../core/models/media.dart';
import '../../core/utils/file_name.dart';
import '../direct/file_probe.dart';
import '../direct/web_client.dart';
import '../download_engine.dart';
import 'page_parser.dart';
import 'resolver.dart';

/// Addresses asked about at most, and at the same time.
const _maxFound = 24;
const _atOnce = 4;

const _maxPage = 5 * 1024 * 1024;
const _maxManifest = 256 * 1024;

const _manifestTypes = {
  'application/vnd.apple.mpegurl',
  'application/x-mpegurl',
  'audio/mpegurl',
  'audio/x-mpegurl',
  'application/dash+xml',
};

/// Names that stand for any video, so the page's title says more.
final _plainName = RegExp(
  r'^(index|master|playlist|manifest|video|audio|source|media|file|stream|'
  r'main|hls|dash|prog_index|[0-9a-f-]{12,}|\d+p?)$',
  caseSensitive: false,
);

/// Looks through the source of a page for video and sound.
class PageStep implements Resolver {
  PageStep(this.web);

  final WebClient web;
  WebSession? _session;

  @override
  ResolveStep get step => ResolveStep.page;

  @override
  bool applies(ResolveContext context) => context.fileExtension == null;

  @override
  Future<ProbeResult?> resolve(ResolveContext context) async {
    final session = await web.open(uncompress: true);
    _session = session;
    try {
      final response = await session.get(Uri.parse(context.url));
      if (response.status >= 400) {
        response.discard();
        throw EngineException('HTTP Error ${response.status}');
      }
      if (!const {
        'text/html',
        'application/xhtml+xml',
      }.contains(response.contentType)) {
        response.discard();
        return null;
      }
      final page = parsePage(
        _text(await _read(response, _maxPage), response),
        response.url,
      );
      var protected = false;
      final found = <({String url, bool stream, String? type, int? size})>[];
      final candidates = page.media.take(_maxFound).toList();
      for (var i = 0; i < candidates.length; i += _atOnce) {
        final checked = await Future.wait([
          for (final url in candidates.skip(i).take(_atOnce))
            _check(session, url, context.url),
        ]);
        for (final media in checked) {
          if (media == null) continue;
          if (media.protected) {
            protected = true;
          } else {
            found.add((
              url: media.url,
              stream: media.stream,
              type: media.type,
              size: media.size,
            ));
          }
        }
      }
      if (found.isEmpty) {
        throw EngineException(
          protected
              ? 'The media on this page is DRM protected'
              : 'Nothing to download was found on the page',
        );
      }
      final title = page.title ?? Uri.parse(context.url).host;
      final names = <String>{};
      return PageMedia(
        url: context.url,
        title: title,
        thumbnailUrl: page.thumbnail,
        items: [
          for (final media in found)
            FoundMedia(
              url: media.url,
              name: _unique(
                _name(Uri.parse(media.url), title, media.type),
                names,
              ),
              isStream: media.stream,
              contentType: media.type,
              size: media.size,
            ),
        ],
      );
    } on EngineException {
      rethrow;
    } on Object catch (e) {
      throw EngineException(webError(e));
    } finally {
      session.close();
    }
  }

  @override
  Future<void> cancel() async => _session?.close();

  /// Null if [url] is no video or sound, or cannot be reached.
  Future<({String url, bool stream, bool protected, String? type, int? size})?>
  _check(WebSession session, String url, String page) async {
    try {
      final path = Uri.parse(url).path.toLowerCase();
      var stream = path.endsWith('.m3u8') || path.endsWith('.mpd');
      var response = await session.get(
        Uri.parse(url),
        referer: page,
        range: stream ? null : 'bytes=0-0',
      );
      if (response.status >= 400) {
        response.discard();
        return null;
      }
      final type = response.contentType;
      if (!stream && _manifestTypes.contains(type)) {
        stream = true;
        response.discard();
        response = await session.get(Uri.parse(url), referer: page);
      }
      if (stream) {
        final text = utf8.decode(
          await _read(response, _maxManifest),
          allowMalformed: true,
        );
        if (!text.contains('#EXTM3U') && !text.contains('<MPD')) return null;
        return (
          url: url,
          stream: true,
          protected: _protected(text),
          type: type,
          size: null,
        );
      }
      response.discard();
      final media =
          type != null &&
          (type.startsWith('video/') ||
              type.startsWith('audio/') ||
              (type == 'application/octet-stream' &&
                  kindForName(path) != MediaKind.file));
      if (!media) return null;
      return (
        url: url,
        stream: false,
        protected: false,
        type: type,
        size: totalSize(response),
      );
    } on Object {
      return null;
    }
  }

  /// Copy protection by a licence server. Plain AES-128, whose key is served
  /// openly, is part of ordinary HLS.
  static bool _protected(String manifest) =>
      manifest.contains('<ContentProtection') ||
      RegExp(
        r'#EXT-X-(SESSION-)?KEY:.*(METHOD=SAMPLE-AES|streamingkeydelivery|'
        r'KEYFORMAT="urn:uuid|playready)',
      ).hasMatch(manifest);

  /// The first [limit] bytes of the answer.
  static Future<Uint8List> _read(WebResponse response, int limit) async {
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.body.timeout(
      const Duration(seconds: 20),
    )) {
      bytes.add(chunk);
      if (bytes.length >= limit) break;
    }
    final all = bytes.takeBytes();
    return Uint8List.sublistView(all, 0, min(all.length, limit));
  }

  static String _text(Uint8List bytes, WebResponse response) {
    final header = response.header('content-type')?.toLowerCase() ?? '';
    return header.contains('iso-8859-1') || header.contains('windows-1252')
        ? latin1.decode(bytes)
        : utf8.decode(bytes, allowMalformed: true);
  }

  static String _name(Uri url, String title, String? type) {
    final name = nameFor(url, type: type);
    final suffix = extensionSuffix(name);
    final manifest = suffix == '.m3u8' || suffix == '.mpd';
    final plain =
        _plainName.hasMatch(stemOf(name)) || name == url.host || manifest;
    final stem = plain ? title : stemOf(name);
    // A stream becomes an mp4 once yt-dlp has put it together.
    return safeFileName(
      '${safeFileName(stem.replaceAll(RegExp(r'[/\\]'), '_'))}'
      '${manifest ? '.mp4' : suffix}',
    );
  }

  static String _unique(String name, Set<String> taken) {
    var result = name;
    for (var n = 2; !taken.add(result); n++) {
      result = '${stemOf(name)} ($n)${extensionSuffix(name)}';
    }
    return result;
  }
}
