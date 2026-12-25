import 'dart:io';

import 'package:flutter/services.dart';

import '../direct/file_host.dart';
import '../download_engine.dart';
import 'engine.g.dart';

/// Direct downloads: partial files next to yt-dlp's, finished ones in the
/// public folders through MediaStore.
class AndroidFileHost implements FileHost {
  AndroidFileHost({EngineHostApi? host}) : _host = host ?? EngineHostApi();

  final EngineHostApi _host;

  @override
  bool get publishCopies => true;

  @override
  Future<Directory> workDir(String taskId) => _call(
    () async => Directory('${(await _host.pythonRuntime()).workRoot}/$taskId'),
  );

  @override
  Future<String> publish(File file) =>
      _call(() => _host.publishFile(file.path));

  @override
  Future<int?> freeSpace(Directory dir) =>
      _call(() => _host.freeSpace(dir.path));

  /// The imported cookies.txt, or null.
  Future<String?> cookieText() => _call(() async {
    final path = await _host.copyCookies();
    if (path == null) return null;
    final copy = File(path);
    try {
      return await copy.readAsString();
    } finally {
      await copy.delete();
    }
  });

  Future<T> _call<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on PlatformException catch (e) {
      throw EngineException(e.message ?? e.code);
    }
  }
}
