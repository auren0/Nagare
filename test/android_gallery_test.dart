import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/utils/wikimedia.dart';
import 'package:nagare/engine/android/wheels.dart';
import 'package:nagare/engine/desktop/fetcher.dart';
import 'package:nagare/engine/download_engine.dart';

/// PyPI that answers with a file whose hash is not the published one.
class _Pypi implements Fetcher {
  @override
  Future<String> text(Uri url) async => jsonEncode({
    'info': {'version': '1.0'},
    'urls': [
      {
        'filename': 'x-1.0-py3-none-any.whl',
        'url': 'https://files.test/x.whl',
        'yanked': false,
        'digests': {'sha256': '0' * 64},
      },
    ],
  });

  @override
  Future<void> file(
    Uri url,
    File target,
    void Function(double?) onProgress,
  ) async => target.writeAsString('tampered');
}

void main() {
  test('a wheel with the wrong checksum is never unpacked', () async {
    final root = await Directory.systemTemp.createTemp('nagare-wheels');
    addTearDown(() => root.delete(recursive: true));
    var unpacked = 0;
    final wheels = Wheels(
      root,
      fetcher: _Pypi(),
      unpack: (_, _) async => unpacked++,
    );
    await expectLater(wheels.install((_) {}), throwsA(isA<EngineException>()));
    expect(unpacked, 0);
    expect(wheels.installed, isFalse);
    expect(root.listSync(), isEmpty);
  });

  test('a Wikimedia thumbnail of a refused width is fixed', () {
    const base = 'https://upload.wikimedia.org/wikipedia/commons';
    expect(
      fixWikimediaLink('$base/thumb/4/47/A.png/640px-A.png'),
      '$base/4/47/A.png',
    );
    expect(
      fixWikimediaLink('$base/thumb/4/47/A.svg/640px-A.svg.png'),
      '$base/thumb/4/47/A.svg/960px-A.svg.png',
    );
    for (final link in [
      '$base/thumb/4/47/A.png/500px-A.png',
      '$base/4/47/A.png',
      'https://example.com/thumb/640px-A.png',
    ]) {
      expect(fixWikimediaLink(link), link);
    }
  });
}
