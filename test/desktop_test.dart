import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/engine/desktop/checksum.dart';
import 'package:nagare/engine/desktop/cookie_store.dart';
import 'package:nagare/engine/desktop/desktop_engine.dart';
import 'package:nagare/engine/desktop/fetcher.dart';
import 'package:nagare/engine/desktop/toolchain.dart';
import 'package:nagare/engine/download_engine.dart';

const _program = 'MZ program';
final _hash = sha256.convert(utf8.encode(_program)).toString();

class _Fetcher implements Fetcher {
  _Fetcher(this.sums);

  String sums;
  var downloads = 0;

  @override
  Future<String> text(Uri url) async => sums;

  @override
  Future<void> file(
    Uri url,
    File target,
    void Function(double?) onProgress,
  ) async {
    downloads++;
    await target.writeAsString(_program);
    onProgress(1);
  }
}

class _Process implements Process {
  _Process(this.out, {this.err = '', this.code = 0});

  final String out;
  final String err;
  final int code;

  @override
  Stream<List<int>> get stdout => Stream.value(utf8.encode(out));

  @override
  Stream<List<int>> get stderr => Stream.value(utf8.encode(err));

  @override
  Future<int> get exitCode async => code;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('nagare'));
  tearDown(() => root.deleteSync(recursive: true));

  group('findChecksum', () {
    test('reads a sha256sum list', () {
      final list = '${'a' * 64}  yt-dlp\n${'B' * 64} *yt-dlp.exe\n';
      expect(findChecksum(list, 'yt-dlp.exe'), 'b' * 64);
      expect(findChecksum(list, 'other.exe'), isNull);
    });

    test('reads the Get-FileHash table of deno', () {
      final table =
          '\r\nAlgorithm : SHA256\r\nHash      : ${'A' * 64}\r\n'
          'Path      : C:\\a\\deno\\target\\release\\deno.zip\r\n\r\n';
      expect(findChecksum(table, 'deno.zip'), 'a' * 64);
      expect(findChecksum(table, 'other.zip'), isNull);
    });
  });

  group('Toolchain', () {
    Toolchain toolchain(Fetcher fetcher) => Toolchain(
      Directory('${root.path}/bin'),
      fetcher: fetcher,
      tools: const [ytDlp],
    );

    test('installs a verified program once', () async {
      final fetcher = _Fetcher('$_hash  yt-dlp.exe');
      final tools = toolchain(fetcher);
      await tools.ensure((_) {});
      await tools.ensure((_) {});
      await tools.update(ytDlp, (_) {});
      expect(File(tools.path('yt-dlp.exe')).readAsStringSync(), _program);
      expect(fetcher.downloads, 1);
    });

    test('keeps nothing when the checksum differs', () async {
      final tools = toolchain(_Fetcher('${'0' * 64}  yt-dlp.exe'));
      await expectLater(tools.ensure((_) {}), throwsA(isA<EngineException>()));
      expect(tools.bin.listSync(), isEmpty);
    });
  });

  group('DesktopDownloadEngine', () {
    late List<String> arguments;

    DesktopDownloadEngine engine(Process Function(List<String>) run) {
      Future<Process> start(String _, List<String> args) async {
        arguments = args;
        return run(args);
      }

      return DesktopDownloadEngine(
        toolchain: Toolchain(
          Directory('${root.path}/bin'),
          fetcher: _Fetcher(''),
          tools: const [],
        ),
        data: root,
        downloads: Directory('${root.path}/out'),
        cookies: CookieStore(root),
        start: start,
        kill: (_) async {},
      );
    }

    const request = DownloadRequest(id: '1', url: '-x', title: 't');

    test('moves the finished file and reports progress', () async {
      File('${root.path}/out/a.mp4').createSync(recursive: true);
      final events = await engine((args) {
        final work = args[args.indexOf('-P') + 1];
        final file = File('$work/a.mp4')..writeAsStringSync('video');
        return _Process('NGR|P|18|1|2\nNGR|D|${file.path}\n');
      }).download(request).toList();

      expect(arguments.sublist(arguments.length - 2), ['--', '-x']);
      expect(events.whereType<ProgressChanged>().single.fraction, 0.5);
      final done = events.last as DownloadCompleted;
      expect(done.path, endsWith('a (2).mp4'));
      expect(done.sizeBytes, 5);
      expect(Directory('${root.path}/work/1').existsSync(), isFalse);
    });

    test('fails with the ERROR line', () async {
      final events = await engine(
        (_) => _Process(
          '',
          err: 'WARNING: w\nERROR: HTTP Error 403: Forbidden\n',
          code: 1,
        ),
      ).download(request).toList();
      expect(
        (events.last as DownloadFailed).message,
        'HTTP Error 403: Forbidden',
      );
    });
  });
}
