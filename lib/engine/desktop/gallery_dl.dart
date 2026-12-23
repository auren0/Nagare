import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../download_engine.dart';
import '../gallerydl/gallery_parser.dart';
import '../image_engine.dart';
import 'cookie_store.dart';
import 'fetcher.dart';
import 'process.dart';
import 'publish.dart';
import 'toolchain.dart';

const _releases =
    'https://codeberg.org/api/v1/repos/mikf/gallery-dl/releases/latest';
const _executable = 'gallery-dl.exe';

/// Most pictures taken from one link, so a whole board cannot run away.
const _range = '1-50';

/// gallery-dl.exe (GPL-2.0) run as a separate program. It is not shipped with
/// the app: the user turns it on, and it comes from its official release.
class GalleryDl implements ImageEngine {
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

  /// A null process is a task that has not started one yet.
  final _tasks = <String, (StreamController<DownloadEvent>, Process?)>{};
  final _probes = <Process>{};
  Future<void>? _installing;

  File get _program => File('${bin.path}/$_executable');

  @override
  bool get installed => _program.existsSync();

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

  /// Runs the program; [url] always goes after `--`.
  Future<(Process, Future<void> Function())> _run(
    List<String> options,
    String url,
  ) async {
    final cookie = await cookies.copyForRun();
    Future<void> cleanUp() async {
      if (cookie != null && cookie.existsSync()) await cookie.delete();
    }

    try {
      final process = await start(_program.path, [
        '--config-ignore',
        '--no-input',
        '--no-colors',
        '--range',
        _range,
        if (cookie != null) ...['--cookies', cookie.path],
        ...options,
        '--',
        url,
      ]);
      return (process, cleanUp);
    } on ProcessException catch (e) {
      await cleanUp();
      throw EngineException(e.message);
    }
  }

  @override
  Future<ImageSet> probeImages(String url) async {
    await install();
    final (process, cleanUp) = await _run(const ['-J'], url);
    _probes.add(process);
    try {
      final out = outputLines(process.stdout).join('\n');
      final err = outputLines(process.stderr).toList();
      final output = await out;
      final errors = await err;
      final code = await process.exitCode;
      if (code != 0) throw EngineException(_error(errors, code));
      return parseGallery(url, output);
    } finally {
      _probes.remove(process);
      await cleanUp();
    }
  }

  Stream<DownloadEvent> download(DownloadRequest request) {
    final id = request.id;
    final controller = StreamController<DownloadEvent>();
    _tasks[id] = (controller, null);
    controller.onListen = () => unawaited(_get(request, controller));
    return controller.stream;
  }

  Future<void> _get(
    DownloadRequest request,
    StreamController<DownloadEvent> out,
  ) async {
    final id = request.id;
    bool cancelled() => _tasks[id]?.$1 != out;
    void finish(DownloadEvent event) {
      if (cancelled()) return;
      _tasks.remove(id);
      out.add(event);
      unawaited(out.close());
    }

    Future<void> Function()? cleanUp;
    try {
      await install();
      if (cancelled()) return;
      final work = Directory('${data.path}/work/$id');
      await work.create(recursive: true);
      final (process, done) = await _run([
        '-D',
        work.path,
        // Short names: the whole path must stay below 260.
        '-f',
        '{category}_{filename[:80]}{num:?_//}.{extension}',
        '--filter',
        'extension in (${imageExtensions.map((e) => "'$e'").join(', ')})',
      ], request.url);
      cleanUp = done;
      if (cancelled()) return await kill(process);
      _tasks[id] = (out, process);
      out.add(StageChanged(id, DownloadStage.downloading));

      // One line per file; "# " marks one that an earlier run already got.
      final lines = outputLines(process.stdout).toList();
      final errors = outputLines(process.stderr).toList();
      final printed = await lines;
      final messages = await errors;
      final code = await process.exitCode;
      if (cancelled()) return;

      final files = [
        for (final line in printed)
          File(line.startsWith('# ') ? line.substring(2) : line),
      ].where((file) => isImagePath(file.path) && file.existsSync());
      if (code != 0 || files.isEmpty) {
        return finish(DownloadFailed(id, _error(messages, code)));
      }
      final saved = <({String path, int sizeBytes})>[];
      for (final file in files) {
        final result = await publishFile(file, downloads);
        saved.add((path: result.path, sizeBytes: await result.length()));
      }
      await work.delete(recursive: true);
      finish(
        DownloadCompleted(
          id,
          path: saved.first.path,
          sizeBytes: saved.first.sizeBytes,
          more: saved.sublist(1),
        ),
      );
    } on Object catch (e) {
      finish(DownloadFailed(id, e is EngineException ? e.message : '$e'));
    } finally {
      await cleanUp?.call();
    }
  }

  static String _error(List<String> stderr, int exitCode) {
    final line = stderr.lastWhere(
      (l) => l.contains('[error]'),
      orElse: () => '',
    );
    return line.isEmpty ? 'gallery-dl exited with code $exitCode' : line.trim();
  }

  Future<void> cancel(String taskId) async {
    final task = _tasks.remove(taskId);
    if (task == null) return;
    // Closing a single-subscription stream completes only after it is consumed.
    unawaited(task.$1.close());
    if (task.$2 case final process?) await kill(process);
  }

  /// Ends every child process before the app exits.
  Future<void> shutdown() async {
    await Future.wait([
      for (final id in _tasks.keys.toList()) cancel(id),
      for (final process in _probes.toList()) kill(process),
    ]);
  }
}
