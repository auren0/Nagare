import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/utils/error_kind.dart';
import 'package:nagare/engine/direct/cookie_jar.dart';
import 'package:nagare/engine/direct/file_downloader.dart';
import 'package:nagare/engine/direct/file_host.dart';
import 'package:nagare/engine/direct/file_probe.dart';
import 'package:nagare/engine/direct/web_client.dart';
import 'package:nagare/engine/download_engine.dart';

class _Host implements FileHost {
  _Host(this.root);

  final Directory root;
  int? free;

  @override
  bool publishCopies = false;

  @override
  Future<Directory> workDir(String taskId) async =>
      Directory('${root.path}/work/$taskId');

  @override
  Future<String> publish(File file) async {
    final out = Directory('${root.path}/done')..createSync(recursive: true);
    final target = '${out.path}/${file.uri.pathSegments.last}';
    return (await file.rename(target)).path;
  }

  @override
  Future<int?> freeSpace(Directory dir) async => free;
}

final _content = utf8.encode('0123456789' * 1000);

void main() {
  late HttpServer server;
  late Directory root;
  late _Host host;
  final ranges = <String?>[];
  String? cookie;

  /// Cuts the first answer off after this many bytes.
  int? cut;

  String url(String path) => 'http://127.0.0.1:${server.port}$path';

  Future<void> serve(HttpRequest request) async {
    final response = request.response;
    final path = request.uri.path;
    switch (path) {
      case '/page':
        response.headers.contentType = ContentType.html;
        response.write('<html></html>');
      case '/moved':
        response.statusCode = 302;
        response.headers.set('location', '/real/data.bin');
        response.headers.set('set-cookie', 'token=abc; Path=/');
      case '/loop':
        response.statusCode = 302;
        response.headers.set('location', '/loop');
      case '/away':
        response.statusCode = 302;
        response.headers.set('location', 'file:///etc/passwd');
      case '/missing':
        response.statusCode = 404;
      default:
        final range = request.headers.value('range');
        ranges.add(range);
        cookie = request.headers.value('cookie');
        final match = RegExp(r'bytes=(\d+)-(\d*)').firstMatch(range ?? '');
        final from = int.parse(match?[1] ?? '0');
        final end = match?[2];
        final to = end == null || end.isEmpty
            ? _content.length - 1
            : int.parse(end);
        response.headers
          ..set('content-type', 'application/pdf')
          ..set('etag', '"v1"');
        if (path == '/named') {
          response.headers.set(
            'content-disposition',
            'attachment; filename="../My: report.pdf"',
          );
        }
        if (match != null) {
          response.statusCode = 206;
          response.headers.set(
            'content-range',
            'bytes $from-$to/${_content.length}',
          );
        }
        response.contentLength = to - from + 1;
        final short = cut;
        if (short != null && end != '0') {
          cut = null;
          final socket = await response.detachSocket();
          socket.add(_content.sublist(from, from + short));
          await socket.flush();
          socket.destroy();
          return;
        }
        response.add(_content.sublist(from, to + 1));
    }
    await response.close();
  }

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(serve);
    root = await Directory.systemTemp.createTemp('nagare_direct');
    host = _Host(root);
    ranges.clear();
    cookie = null;
    cut = null;
  });

  tearDown(() async {
    await server.close(force: true);
    await root.delete(recursive: true);
  });

  FileDownloader downloader({WebClient web = const WebClient()}) =>
      FileDownloader(
        host: host,
        web: web,
        firstDelay: const Duration(milliseconds: 1),
      );

  DownloadRequest request(String path, {String name = 'data.pdf'}) =>
      DownloadRequest(
        id: '1',
        url: url(path),
        title: name,
        fileName: name,
        direct: true,
      );

  Future<DownloadEvent> finish(DownloadRequest r, {FileDownloader? by}) =>
      (by ?? downloader()).download(r).last;

  test('probes a file without reading it', () async {
    final session = await const WebClient().open();
    final file = await probeFile(session, url('/named'));
    session.close();
    expect(file!.name, 'My_ report.pdf');
    expect(file.size, _content.length);
    expect(file.contentType, 'application/pdf');
    expect(ranges, ['bytes=0-0']);
  });

  test('a web page is not a file, and a bad status is an error', () async {
    final session = await const WebClient().open();
    addTearDown(session.close);
    expect(await probeFile(session, url('/page')), isNull);
    await expectLater(
      probeFile(session, url('/missing')),
      throwsA(isA<EngineException>()),
    );
  });

  test('downloads, redirects, keeps cookies of the server', () async {
    final done = await finish(request('/moved')) as DownloadCompleted;
    expect(done.sizeBytes, _content.length);
    expect(File(done.path).readAsBytesSync(), _content);
    expect(done.path, endsWith('data.pdf'));
    expect(cookie, 'token=abc');
    expect(Directory('${root.path}/work/1').existsSync(), isFalse);
  });

  test('sends the imported cookies to their site only', () async {
    final web = WebClient(
      cookies: () async =>
          '# Netscape HTTP Cookie File\n'
          '127.0.0.1\tFALSE\t/\tFALSE\t0\tsession\tsecret\n'
          '.other.com\tTRUE\t/\tFALSE\t0\telse\tno\n',
    );
    await finish(request('/data'), by: downloader(web: web));
    expect(cookie, 'session=secret');
  });

  test('a broken connection resumes where it stopped', () async {
    cut = 4000;
    final done = await finish(request('/data')) as DownloadCompleted;
    expect(File(done.path).readAsBytesSync(), _content);
    expect(ranges.length, 2);
    expect(ranges.last, startsWith('bytes='));
    expect(ranges.last, isNot('bytes=0-'));
  });

  test('a partial file from before is continued', () async {
    final work = Directory('${root.path}/work/1')..createSync(recursive: true);
    File('${work.path}/file.part').writeAsBytesSync(_content.sublist(0, 2500));
    File('${work.path}/meta.json').writeAsStringSync(
      jsonEncode({
        'url': url('/data'),
        'total': _content.length,
        'validator': '"v1"',
      }),
    );
    final done = await finish(request('/data')) as DownloadCompleted;
    expect(ranges, ['bytes=2500-']);
    expect(File(done.path).readAsBytesSync(), _content);
  });

  test('cancel keeps the partial file', () async {
    final files = downloader();
    final events = files.download(request('/data')).listen(null);
    await events.cancel();
    expect(await files.cancel('1'), isTrue);
    expect(await files.cancel('1'), isFalse);
  });

  test('redirects are limited and stay on the web', () async {
    for (final path in ['/loop', '/away', '/missing']) {
      final event = await finish(request(path)) as DownloadFailed;
      expect(event.message, isNotEmpty, reason: path);
    }
  });

  test('a page instead of the file is refused', () async {
    final event = await finish(request('/page')) as DownloadFailed;
    expect(event.message, contains('web page'));
  });

  test('a full drive is reported before writing', () async {
    host.free = 1024;
    final event = await finish(request('/data')) as DownloadFailed;
    expect(classifyError(event.message), ErrorKind.noSpace);
  });

  test('cookies of another site are not taken from a server', () {
    final jar = CookieJar()
      ..set(
        Uri.parse('https://a.example.com/'),
        name: 'x',
        value: '1',
        domain: 'evil.com',
      )
      ..set(
        Uri.parse('https://a.example.com/'),
        name: 'y',
        value: '2',
        domain: '.example.com',
        secure: true,
      );
    expect(jar.headerFor(Uri.parse('https://evil.com/')), isNull);
    expect(jar.headerFor(Uri.parse('https://b.example.com/x')), 'y=2');
    expect(jar.headerFor(Uri.parse('http://b.example.com/x')), isNull);
  });
}
