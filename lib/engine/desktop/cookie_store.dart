import 'dart:io';

import '../download_engine.dart';

/// Netscape cookies.txt in the app's own folder. Cookies are secrets: never log
/// their content.
class CookieStore {
  CookieStore(this.dir);

  final Directory dir;

  static const _maxSize = 5 * 1024 * 1024;
  static final _header = RegExp(r'^\uFEFF?#( Netscape)? HTTP Cookie File');

  File get _file => File('${dir.path}/cookies.txt');
  Directory get _runs => Directory('${dir.path}/cookie-runs');
  var _run = 0;

  bool get exists => _file.existsSync();

  Future<void> import(File source) async {
    if (await source.length() > _maxSize) {
      throw const EngineException('The file is too large');
    }
    final String text;
    try {
      text = await source.readAsString();
    } on FileSystemException {
      throw const EngineException('Cannot read the file');
    }
    if (!_header.hasMatch(text)) {
      throw const EngineException('Not a Netscape cookies.txt file');
    }
    await dir.create(recursive: true);
    await _file.writeAsString(text);
  }

  /// The content, for our own requests; null if none were imported.
  Future<String?> text() async => exists ? await _file.readAsString() : null;

  Future<void> delete() async {
    if (exists) await _file.delete();
  }

  /// yt-dlp rewrites the cookie file when it exits, so each run gets its own
  /// copy and parallel downloads cannot corrupt the original.
  Future<File?> copyForRun() async {
    if (!exists) return null;
    await _runs.create(recursive: true);
    return _file.copy('${_runs.path}/run${_run++}.txt');
  }

  Future<void> clearRunCopies() async {
    if (_runs.existsSync()) await _runs.delete(recursive: true);
  }
}
