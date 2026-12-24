import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../desktop/fetcher.dart';
import '../download_engine.dart';
import '../gallerydl/gallery_engine.dart';
import 'engine.g.dart';
import 'wheels.dart';

/// gallery-dl from PyPI, run by the Python that youtubedl-android brings, as a
/// separate process.
class AndroidGalleryDl extends GalleryEngine {
  AndroidGalleryDl({
    required Directory root,
    EngineHostApi? host,
    Fetcher? fetcher,
  }) : _host = host ?? EngineHostApi() {
    _wheels = Wheels(root, fetcher: fetcher ?? HttpFetcher(), unpack: _unpack);
  }

  final EngineHostApi _host;
  late final Wheels _wheels;

  /// The progress of the download after switching it on.
  final setup = ValueNotifier<EngineSetup?>(null);

  Future<void>? _installing;

  @override
  bool get installed => _wheels.installed;

  @override
  int get megabytes => 2;

  @override
  Future<void> install() async {
    if (installed) return;
    await (_installing ??= _download(_wheels.install)
        .whenComplete(() => _installing = null));
  }

  @override
  Future<void> update() => _download(_wheels.update);

  Future<void> _download(
    Future<void> Function(void Function(double?)) action,
  ) async {
    try {
      await action(
        (fraction) => setup.value = EngineSetup('gallery-dl', fraction),
      );
    } on EngineException {
      rethrow;
    } on Object catch (e) {
      throw EngineException('$e');
    } finally {
      setup.value = null;
    }
  }

  Future<Process> _python(
    List<String> arguments, {
    Map<String, String> extra = const {},
  }) async {
    final PythonRuntime runtime;
    try {
      runtime = await _host.pythonRuntime();
    } on PlatformException catch (e) {
      throw EngineException(e.message ?? e.code);
    }
    return Process.start(
      runtime.python,
      arguments,
      environment: {...runtime.environment, ...extra},
      // Python looks for modules there first: a directory only we write to.
      workingDirectory: _wheels.root.path,
    );
  }

  Future<void> _unpack(File wheel, Directory into) async {
    final process = await _python([
      '-m',
      'zipfile',
      '-e',
      wheel.path,
      into.path,
    ]);
    process.stdout.drain<void>();
    process.stderr.drain<void>();
    if (await process.exitCode != 0) {
      throw const EngineException('Cannot unpack gallery-dl');
    }
  }

  @override
  Future<Process> launch(List<String> arguments) => _python(
    ['-m', 'gallery_dl', ...arguments],
    extra: {'PYTHONPATH': _wheels.site.path},
  );

  @override
  Future<void> stop(Process process) async {
    process.kill();
    await process.exitCode;
  }

  @override
  Future<File?> copyCookies() async {
    final path = await _host.copyCookies();
    return path == null ? null : File(path);
  }

  @override
  Future<Directory> workDir(String taskId) async =>
      Directory('${(await _host.pythonRuntime()).workRoot}/$taskId');

  @override
  Future<({String path, int sizeBytes})> publish(File file) async {
    final size = await file.length();
    try {
      return (path: await _host.publishImage(file.path), sizeBytes: size);
    } on PlatformException catch (e) {
      throw EngineException(e.message ?? e.code);
    }
  }
}
