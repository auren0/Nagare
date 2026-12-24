import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../download_engine.dart';
import '../gallerydl/gallery_engine.dart';
import 'cookie_store.dart';
import 'fetcher.dart';
import 'process.dart';
import 'publish.dart';
import 'toolchain.dart';

const _releases =
    'https://codeberg.org/api/v1/repos/mikf/gallery-dl/releases/latest';
const _executable = 'gallery-dl.exe';

/// gallery-dl.exe from its own release on Codeberg.
class GalleryDl extends GalleryEngine {
  GalleryDl({
    required this.bin,
    required this.data,
    required this.downloads,
    required this.cookies,
    required this.fetcher,
    required this.report,
    this.start = Process.start,
    this.kill = killTree,
  });

  final Directory bin;
  final Directory data;
  final Directory downloads;
  final CookieStore cookies;
  final Fetcher fetcher;

  /// Shows the progress of the program's own download; null ends it.
  final void Function(EngineSetup?) report;
  final ProcessStarter start;
  final Future<void> Function(Process) kill;

  Future<void>? _installing;

  File get _program => File('${bin.path}/$_executable');

  @override
  bool get installed => _program.existsSync();

  @override
  int get megabytes => 22;

  @override
  Future<void> install() async {
    if (installed) return;
    await (_installing ??= _download((chain, tool) => chain.ensure(report))
        .whenComplete(() => _installing = null));
  }

  @override
  Future<void> update() =>
      _download((chain, tool) => chain.update(tool, report));

  Future<void> _download(Future<void> Function(Toolchain, Tool) action) async {
    try {
      final tool = await _latest();
      await action(Toolchain(bin, fetcher: fetcher, tools: [tool]), tool);
    } on EngineException {
      rethrow;
    } on Object catch (e) {
      throw EngineException('$e');
    } finally {
      report(null);
    }
  }

  /// The addresses of the newest release, whose file names carry no version.
  Future<Tool> _latest() async {
    final release = jsonDecode(await fetcher.text(Uri.parse(_releases)));
    final assets = {
      for (final asset in (release as Map)['assets'] as List)
        (asset as Map)['name']: asset['browser_download_url'] as String,
    };
    final program = assets[_executable];
    final sums = assets['SHA256SUMS'];
    if (program == null || sums == null) {
      throw const EngineException('No gallery-dl build in the latest release');
    }
    return Tool(
      name: 'gallery-dl',
      url: program,
      checksums: sums,
      executable: _executable,
    );
  }

  @override
  Future<Process> launch(List<String> arguments) =>
      start(_program.path, arguments);

  @override
  Future<void> stop(Process process) => kill(process);

  @override
  Future<File?> copyCookies() => cookies.copyForRun();

  @override
  Future<Directory> workDir(String taskId) async =>
      Directory('${data.path}/work/$taskId');

  @override
  Future<({String path, int sizeBytes})> publish(File file) async {
    final result = await publishFile(file, downloads);
    return (path: result.path, sizeBytes: await result.length());
  }
}
