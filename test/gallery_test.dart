import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/engine/desktop/cookie_store.dart';
import 'package:nagare/engine/desktop/fetcher.dart';
import 'package:nagare/engine/desktop/gallery_dl.dart';
import 'package:nagare/engine/download_engine.dart';
import 'package:nagare/engine/gallerydl/gallery_parser.dart';

/// Serves a release of gallery-dl whose checksum list does not match.
class _Release implements Fetcher {
  @override
  Future<String> text(Uri url) async => url.path.endsWith('latest')
      ? jsonEncode({
          'assets': [
            for (final name in ['gallery-dl.exe', 'SHA256SUMS'])
              {'name': name, 'browser_download_url': 'https://x.test/$name'},
          ],
        })
      : '${'0' * 64}  gallery-dl.exe\n';

  @override
  Future<void> file(Uri url, File target, void Function(double?) onProgress) =>
      target.writeAsString('not the program');
}

void main() {
  test('keeps the pictures and names them from the metadata', () {
    final set = parseGallery(
      'https://pin.it/x',
      jsonEncode([
        [
          2,
          {'title': 'board'},
        ],
        [
          3,
          'https://i.test/a.gif',
          {
            'extension': 'gif',
            'title': '',
            'description': 'A  cat\nwaves',
            'pinner': {'full_name': 'Ann'},
          },
        ],
        [
          3,
          'text:caption',
          {'extension': 'txt'},
        ],
        [
          3,
          'ytdl:https://i.test/v.m3u8',
          {'extension': 'mp4'},
        ],
        [
          3,
          'https://i.test/b.jpg',
          {'extension': 'jpg'},
        ],
      ]),
    );
    expect(set.count, 2);
    expect(set.title, 'A cat waves');
    expect(set.uploader, 'Ann');
    expect(set.thumbnailUrl, 'https://i.test/a.gif');
  });

  test('a link without pictures is an error', () {
    expect(
      () => parseGallery('u', '[[-1, {"error": "NotFoundError"}]]'),
      throwsA(isA<EngineException>()),
    );
  });

  test('a program with the wrong checksum is not installed', () async {
    final root = await Directory.systemTemp.createTemp('nagare-gdl');
    addTearDown(() => root.delete(recursive: true));
    final gallery = GalleryDl(
      bin: Directory('${root.path}/bin'),
      data: root,
      downloads: root,
      cookies: CookieStore(root),
      fetcher: _Release(),
      report: (_) {},
    );
    await expectLater(gallery.install(), throwsA(isA<EngineException>()));
    expect(gallery.installed, isFalse);
  });

  test('the file type follows the extension', () {
    expect(isImagePath(r'C:\a\B.GIF'), isTrue);
    expect(isImagePath('/a/b.mp4'), isFalse);
    expect(MediaKind.values.byName('image'), MediaKind.image);
    expect(const DownloadCompleted('1', path: 'a.jpg').more, isEmpty);
  });
}
