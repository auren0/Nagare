import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/core/utils/error_kind.dart';
import 'package:nagare/core/utils/web_url.dart';
import 'package:nagare/engine/download_engine.dart';
import 'package:nagare/engine/image_engine.dart';
import 'package:nagare/engine/resolver/media_step.dart';
import 'package:nagare/engine/resolver/pictures_step.dart';
import 'package:nagare/engine/resolver/resolver.dart';
import 'package:nagare/engine/ytdlp/probe_parser.dart';

import 'fake_engine.dart';

/// Answers with [answer], fails with [error] or has nothing.
class _Step implements Resolver {
  _Step(this.step, {this.answer, this.error, this.silent = false});

  @override
  final ResolveStep step;
  final ProbeResult? answer;
  final String? error;
  final bool silent;
  var asked = 0;
  var cancelled = 0;

  @override
  bool applies(ResolveContext context) => true;

  @override
  Future<ProbeResult?> resolve(ResolveContext context) async {
    asked++;
    if (silent) return Completer<ProbeResult?>().future;
    if (error case final error?) throw EngineException(error);
    return answer;
  }

  @override
  Future<void> cancel() async => cancelled++;
}

const _found = MediaInfo(url: 'https://example.com/v', title: 'Found');

class _Direct extends FakeDownloadEngine {
  _Direct(this.extension);

  final String extension;

  @override
  Future<ProbeResult> probe(String url) async =>
      MediaInfo(url: url, title: 'a', directExtension: extension);
}

class _NoImages extends Fake implements ImageEngine {}

ResolverChain _chain(List<Resolver> steps, {List<ResolveStep>? seen}) =>
    ResolverChain(
      steps,
      limit: const Duration(seconds: 45),
      onStep: seen?.add,
    );

Matcher _fails(ErrorKind kind) =>
    throwsA(isA<ResolveException>().having((e) => e.kind, 'kind', kind));

void main() {
  const url = 'https://example.com/v';

  test('the first answer ends the chain', () async {
    final seen = <ResolveStep>[];
    final last = _Step(ResolveStep.page);
    final result = await _chain([
      _Step(ResolveStep.media, error: 'ERROR: Unsupported URL'),
      _Step(ResolveStep.file),
      _Step(ResolveStep.pictures, answer: _found),
      last,
    ], seen: seen).resolve(ResolveContext(url));

    expect(result, same(_found));
    expect(seen, [ResolveStep.media, ResolveStep.file, ResolveStep.pictures]);
    expect(last.asked, 0);
  });

  test('the best explanation wins and the log keeps all of them', () async {
    final chain = _chain([
      _Step(ResolveStep.media, error: 'ERROR: Unsupported URL: x'),
      _Step(ResolveStep.file, error: 'HTTP Error 401'),
    ]);
    await expectLater(
      chain.resolve(ResolveContext(url)),
      throwsA(
        isA<ResolveException>()
            .having((e) => e.kind, 'kind', ErrorKind.loginRequired)
            .having((e) => e.message, 'log', contains('yt-dlp: ERROR'))
            .having((e) => e.message, 'log', contains('HTTP: HTTP Error')),
      ),
    );
  });

  test('nothing anywhere', () async {
    await expectLater(
      _chain([_Step(ResolveStep.media)]).resolve(ResolveContext(url)),
      _fails(ErrorKind.nothingFound),
    );
  });

  test('copy protection stops the chain, fallback or not', () async {
    final next = _Step(ResolveStep.page, answer: _found);
    final context = ResolveContext(url)..fallback = _found;
    await expectLater(
      _chain([
        _Step(ResolveStep.media, error: 'This video is DRM protected'),
        next,
      ]).resolve(context),
      _fails(ErrorKind.drm),
    );
    expect(next.asked, 0);
  });

  test('only http and https are opened', () async {
    final step = _Step(ResolveStep.media, answer: _found);
    for (final bad in [
      'file:///C:/Windows/system.ini',
      'ftp://example.com/a',
      'content://media/1',
      'javascript:alert(1)',
      'data:text/html,a',
      'example.com/a',
      'https://',
    ]) {
      expect(isWebLink(bad), isFalse, reason: bad);
      await expectLater(
        _chain([step]).resolve(ResolveContext(bad)),
        _fails(ErrorKind.unsupported),
      );
    }
    expect(step.asked, 0);
    expect(isWebLink('HTTP://Example.com/a'), isTrue);
  });

  testWidgets('a step that stays silent is given up for the next', (t) async {
    final silent = _Step(ResolveStep.media, silent: true);
    ProbeResult? result;
    unawaited(
      _chain([silent, _Step(ResolveStep.file, answer: _found)])
          .resolve(ResolveContext(url))
          .then((r) => result = r),
    );
    await t.pump(const Duration(seconds: 46));
    expect(result, same(_found));
    expect(silent.cancelled, 1);
  });

  test('cancel stops the running step and tries no other', () async {
    final silent = _Step(ResolveStep.media, silent: true);
    final next = _Step(ResolveStep.file, answer: _found);
    final chain = ResolverChain([
      silent,
      next,
    ], limit: const Duration(milliseconds: 20));
    final done = expectLater(
      chain.resolve(ResolveContext(url)),
      throwsA(isA<EngineException>()),
    );
    chain.cancel();
    await done;
    expect(silent.cancelled, greaterThan(0));
    expect(next.asked, 0);
  });

  test('a plain file is left to the direct step', () async {
    final step = MediaStep(_Direct('unknown_video'), filesElsewhere: true);
    final context = ResolveContext(url);
    expect(await step.resolve(context), isNull);
    expect(context.fileExtension, 'unknown_video');
    expect(context.fallback, isNull);

    final video = ResolveContext(url);
    final direct = MediaStep(_Direct('mp4'), filesElsewhere: true);
    expect(await direct.resolve(video), isNull);
    expect(video.fallback, isA<MediaInfo>());
    // Its sound alone is still taken by yt-dlp.
    final audio = ResolveContext(url, kind: MediaKind.audio);
    expect(await direct.resolve(audio), isA<MediaInfo>());
  });

  test('gallery-dl is not asked about other kinds of files', () {
    final step = PicturesStep(_NoImages());
    expect(step.applies(ResolveContext(url)), isTrue);
    expect(step.applies(ResolveContext(url)..fileExtension = 'jpg'), isTrue);
    expect(step.applies(ResolveContext(url)..fileExtension = 'zip'), isFalse);
  });

  test('videos on one page are taken by their own addresses', () {
    const page = 'https://example.com/page';
    String entry(int n, String media) =>
        '{"id":"page-$n","title":"Clips ($n)","webpage_url":"$page",'
        '"url":"$media","formats":[{"width":640,"height":360}]}';
    String playlist(List<String> entries) =>
        '{"_type":"playlist","title":"Clips","webpage_url":"$page",'
        '"entries":[${entries.join(',')}]}';

    final one =
        parseProbe(
              page,
              playlist([
                entry(1, 'https://cdn.example.com/a.mp4'),
                entry(2, 'https://cdn.example.com/a.mp4'),
              ]),
            )
            as MediaInfo;
    expect(one.url, 'https://cdn.example.com/a.mp4');
    expect(one.referer, page);
    expect(one.heights, [360]);

    final two =
        parseProbe(
              page,
              playlist([
                entry(1, 'https://cdn.example.com/a.mp4'),
                entry(2, 'https://cdn.example.com/b.mp4'),
              ]),
            )
            as PlaylistInfo;
    expect(two.entries.map((e) => e.url), [
      'https://cdn.example.com/a.mp4',
      'https://cdn.example.com/b.mp4',
    ]);
    expect(two.entries.first.referer, page);
  });
}
