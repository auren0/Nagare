import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../desktop/checksum.dart';
import '../desktop/fetcher.dart';
import '../download_engine.dart';

/// gallery-dl and what it needs to run. All are pure Python wheels.
const _packages = [
  'gallery-dl',
  'requests',
  'urllib3',
  'idna',
  'certifi',
  'charset-normalizer',
];

typedef _Wheel = ({String file, Uri url, String sha256, String version});

/// Downloads the wheels from PyPI, checks their SHA-256 and unpacks them into
/// one directory for `PYTHONPATH`.
class Wheels {
  Wheels(this.root, {required this.fetcher, required this.unpack});

  final Directory root;
  final Fetcher fetcher;

  /// Extracts a wheel (a zip file) into a directory.
  final Future<void> Function(File wheel, Directory into) unpack;

  Directory get site => Directory(p.join(root.path, 'site'));

  /// Holds the installed gallery-dl version; written last.
  File get _version => File(p.join(site.path, '.version'));

  bool get installed => _version.existsSync();

  /// Downloads everything again if PyPI has another gallery-dl.
  Future<void> update(void Function(double? fraction) progress) async {
    if (installed) {
      final latest = await _latest(_packages.first);
      if (_version.readAsStringSync() == latest.version) return;
    }
    await install(progress);
  }

  Future<void> install(void Function(double? fraction) progress) async {
    final staging = Directory(p.join(root.path, 'staging'));
    if (staging.existsSync()) await staging.delete(recursive: true);
    await staging.create(recursive: true);
    try {
      var version = '';
      for (final (i, name) in _packages.indexed) {
        progress(i / _packages.length);
        final wheel = await _latest(name);
        final file = File(p.join(root.path, p.basename(wheel.file)));
        try {
          await fetcher.file(wheel.url, file, (_) {});
          if (await sha256Of(file) != wheel.sha256) {
            throw EngineException('Checksum mismatch for ${wheel.file}');
          }
          await unpack(file, staging);
        } finally {
          if (file.existsSync()) await file.delete();
        }
        if (i == 0) version = wheel.version;
      }
      await File(p.join(staging.path, '.version')).writeAsString(version);
      if (site.existsSync()) await site.delete(recursive: true);
      await staging.rename(site.path);
    } finally {
      if (staging.existsSync()) await staging.delete(recursive: true);
    }
  }

  Future<_Wheel> _latest(String package) async {
    final json = jsonDecode(
      await fetcher.text(Uri.https('pypi.org', '/pypi/$package/json')),
    );
    if (json case {
      'info': {'version': final String version},
      'urls': final List<Object?> files,
    }) {
      for (final file in files) {
        if (file
            case {
              'filename': final String name,
              'url': final String url,
              'yanked': false,
              'digests': {'sha256': final String sha256},
            }
            when name.endsWith('-none-any.whl')) {
          return (
            file: name,
            url: Uri.parse(url),
            sha256: sha256,
            version: version,
          );
        }
      }
    }
    throw EngineException('No wheel of $package on PyPI');
  }
}
