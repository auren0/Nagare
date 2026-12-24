import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/engine/download_engine.dart';
import 'package:nagare/engine/ytdlp/args.dart';
import 'package:nagare/engine/ytdlp/probe_parser.dart';
import 'package:nagare/engine/ytdlp/progress_parser.dart';

void main() {
  group('probe', () {
    test('video: heights are the smaller side, best first', () {
      final result = parseProbe('https://x/v', '''
        {"title": "Short", "channel": "Me", "duration": 12.5, "formats": [
          {"vcodec": "h264", "width": 720, "height": 1280},
          {"vcodec": "vp9", "width": 1080, "height": 1920},
          {"vcodec": "av01", "width": 1080, "height": 1920},
          {"vcodec": "none", "width": null, "height": null},
          {"vcodec": "images", "ext": "mhtml", "width": 48, "height": 27}
        ]}''');
      expect(result, isA<MediaInfo>());
      result as MediaInfo;
      expect(result.heights, [1080, 720]);
      expect(result.uploader, 'Me');
      expect(result.duration, const Duration(milliseconds: 12500));
    });

    test('playlist entries without a link are skipped', () {
      final result = parseProbe('https://x/list', '''
        {"_type": "playlist", "title": "Mix", "entries": [
          {"url": "https://x/1", "title": "One"}, {"title": "no link"}
        ]}''');
      result as PlaylistInfo;
      expect(result.entries.single.url, 'https://x/1');
    });

    test('unreadable output throws', () {
      expect(
        () => parseProbe('https://x', 'oops'),
        throwsA(isA<EngineException>()),
      );
    });
  });

  test('subtitles: uploaded ones and the spoken language, no translations', () {
    final tracks = parseSubtitles({
      'language': 'en',
      'subtitles': {
        'de': [
          {'name': 'German'},
        ],
        'live_chat': [],
        '-all': [],
      },
      'automatic_captions': {
        'en-orig': [
          {'name': 'English (Original)'},
        ],
        'en': [],
        'fr': [],
      },
    });
    expect(tracks.map((t) => (t.code, t.auto)), [
      ('de', false),
      ('en-orig', true),
    ]);
  });

  group('progress', () {
    double fraction(List<DownloadEvent> events) =>
        events.whereType<ProgressChanged>().single.fraction;

    test('merged files are weighted by size and never go back', () {
      final parser = ProgressParser('t')
        ..parse(
          'NGR|F|[{"format_id": "399", "filesize": 900},'
          ' {"format_id": "251", "filesize_approx": 100}]',
        );
      final first = parser.parse('NGR|P|399|450|900');
      expect((first.first as StageChanged).stage, DownloadStage.downloading);
      expect(fraction(first), closeTo(0.45, 1e-9));
      expect(fraction(parser.parse('NGR|P|399|900|900')), closeTo(0.9, 1e-9));
      expect(fraction(parser.parse('NGR|P|251|50|100.0')), closeTo(0.95, 1e-9));
      expect(parser.parse('NGR|P|251|10|100'), isEmpty);
      final done = parser.parse('NGR|PP').single as StageChanged;
      expect(done.stage, DownloadStage.processing);
    });

    test('single file', () {
      final parser = ProgressParser('t')..parse('NGR|F|NA');
      expect(fraction(parser.parse('NGR|P|h264|1|4')), 0.25);
    });

    test('the chosen resolution is the smaller side', () {
      final parser = ProgressParser('t');
      final vertical = parser.parse('NGR|M|1080|1920|mp4').single as MediaFound;
      expect((vertical.resolution, vertical.format), (1080, 'mp4'));
      final unknown = parser.parse('NGR|M|NA|NA|m4a').single as MediaFound;
      expect((unknown.resolution, unknown.format), (null, 'm4a'));
    });

    test('unknown totals and other output are ignored', () {
      final parser = ProgressParser('t')..parse('NGR|F|NA');
      expect(parser.parse('[youtube] Downloading webpage'), isEmpty);
      expect(
        parser.parse('NGR|P|1|10|NA').whereType<ProgressChanged>(),
        isEmpty,
      );
    });
  });

  group('args', () {
    DownloadRequest request({
      MediaKind kind = MediaKind.video,
      int? height,
      List<String> subtitles = const [],
    }) => DownloadRequest(
      id: '1',
      url: 'https://x/v',
      title: 't',
      kind: kind,
      maxHeight: height,
      subtitles: subtitles,
    );

    test('quality limits the sort, the URL is not among the options', () {
      final args = downloadArgs(request(height: 720));
      expect(args, contains('lang,res:720,fps,vcodec:h264,acodec:aac'));
      expect(args, isNot(contains('https://x/v')));
    });

    test('audio extracts m4a', () {
      final args = downloadArgs(request(kind: MediaKind.audio));
      expect(args, containsAllInOrder(['-x', '--audio-format', 'm4a']));
    });

    test('chosen subtitles are embedded', () {
      expect(downloadArgs(request()), isNot(contains('--embed-subs')));
      final args = downloadArgs(request(subtitles: ['de', 'en-orig']));
      expect(args, containsAllInOrder(['--sub-langs', 'de,en-orig']));
      expect(args, contains('--embed-subs'));
    });
  });
}
