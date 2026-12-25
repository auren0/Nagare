import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/core/utils/error_kind.dart';
import 'package:nagare/engine/direct/web_client.dart';
import 'package:nagare/engine/download_engine.dart';
import 'package:nagare/engine/resolver/page_parser.dart';
import 'package:nagare/engine/resolver/page_step.dart';
import 'package:nagare/engine/resolver/resolver.dart';

const _html = r'''
<html><head><title>Fallback</title>
<meta property="og:title" content="My clip">
<meta property="og:video" content="https://cdn.example.com/og.mp4">
<meta property="og:image" content="/cover.jpg">
<script type="application/ld+json">
{"@graph": [{"@type": "VideoObject", "contentUrl": "/ld/clip.webm",
 "embedUrl": "https://example.com/embed/1"}]}
</script></head><body>
<video src="clips/a.mp4"><source src="//cdn.example.com/b.m3u8"></video>
<a href="/download/c.mp3">sound</a><a href="/about">about</a>
<a href="file:///etc/passwd.mp4">no</a>
<script>var s = {"hls":"https:\/\/cdn.example.com\/live\/index.m3u8?t=1&u=2",
"poster": "https://cdn.example.com/x.mp4.jpg", "dash": "dash/m.mpd"};</script>
</body></html>
''';

void main() {
  test('finds media in tags, data and scripts', () {
    final page = parsePage(_html, Uri.parse('https://example.com/p/1'));
    expect(page.title, 'My clip');
    expect(page.thumbnail, 'https://example.com/cover.jpg');
    expect(page.media, [
      'https://cdn.example.com/og.mp4',
      'https://example.com/p/clips/a.mp4',
      'https://cdn.example.com/b.m3u8',
      'https://example.com/ld/clip.webm',
      'https://example.com/download/c.mp3',
      'https://cdn.example.com/live/index.m3u8?t=1&u=2',
      'https://example.com/p/dash/m.mpd',
    ]);
  });

  group('page step', () {
    late HttpServer server;
    var manifest = '';
    var body = '';

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        final response = request.response;
        switch (request.uri.path) {
          case '/page':
            response.headers.contentType = ContentType.html;
            response.write(body);
          case '/index.m3u8':
            response.headers.set(
              'content-type',
              'application/vnd.apple.mpegurl',
            );
            response.write(manifest);
          case '/film.mp4':
            response.headers.set('content-type', 'video/mp4');
            response.contentLength = 2048;
            response.add(List.filled(2048, 0));
          default:
            response.statusCode = 404;
        }
        await response.close();
      });
    });

    tearDown(() => server.close(force: true));

    Future<ProbeResult?> scan() =>
        PageStep(const WebClient())
            .resolve(ResolveContext('http://127.0.0.1:${server.port}/page'));

    test('offers what is really there, with sizes and names', () async {
      manifest = '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\nlow.m3u8\n';
      body =
          '<title>Trip</title><video src="/index.m3u8"></video>'
          '<a href="/film.mp4">a</a><a href="/gone.mp4">b</a>';
      final found = await scan() as PageMedia;
      expect(found.items.map((e) => e.name), ['Trip.mp4', 'film.mp4']);
      expect(found.items.first.isStream, isTrue);
      expect(found.items.last.size, 2048);
    });

    test('a protected stream is not offered', () async {
      manifest =
          '#EXTM3U\n#EXT-X-KEY:METHOD=SAMPLE-AES,URI="skd://k",'
          'KEYFORMAT="com.apple.streamingkeydelivery"\n';
      body = '<video src="/index.m3u8"></video>';
      await expectLater(
        scan(),
        throwsA(
          isA<EngineException>().having(
            (e) => classifyError(e.message),
            'kind',
            ErrorKind.drm,
          ),
        ),
      );
    });

    test('a page without media says so', () async {
      body = '<title>Nothing</title><p>text</p>';
      await expectLater(
        scan(),
        throwsA(
          isA<EngineException>().having(
            (e) => classifyError(e.message),
            'kind',
            ErrorKind.nothingFound,
          ),
        ),
      );
    });
  });
}
