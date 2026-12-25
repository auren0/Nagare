import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../download_engine.dart';
import '../ytdlp/args.dart';
import '../ytdlp/probe_parser.dart';
import '../ytdlp/progress_parser.dart';
import 'cookie_store.dart';
import 'gallery_dl.dart';
import 'process.dart';
import 'publish.dart';
import 'toolchain.dart';

/// Line printed with the path of the finished file.
const _filePrefix = '${outputPrefix}D|';

class _Task {
  _Task(this.out);

  final StreamController<DownloadEvent> out;
  Process? process;
}

/// yt-dlp.exe run as a child process.
class DesktopDownloadEngine implements DownloadEngine {
  DesktopDownloadEngine({
    required this.toolchain,
    required this.data,
    required this.downloads,
    required this.cookies,
    this.images,
    this.start = Process.start,
    this.kill = killTree,
  });

  final Toolchain toolchain;

  /// Holds partial files and caches.
  final Directory data;

  /// Where finished files go.
  final Directory downloads;
  final CookieStore cookies;

  /// Runs the downloads of pictures.
  GalleryDl? images;
  final ProcessStarter start;
  final Future<void> Function(Process) kill;

  /// What the first-run download is doing; null when nothing is downloading.
  final setup = ValueNotifier<EngineSetup?>(null);

  final _tasks = <String, _Task>{};
  final _probes = <Process>{};
  Future<void>? _ready;

  Directory _work(String taskId) => Directory('${data.path}/work/$taskId');

  /// A failed set-up is tried again by the next call.
  @override
  Future<void> init() => _ready ??= _setUp().onError<Object>((error, stack) {
    _ready = null;
    Error.throwWithStackTrace(_asEngineError(error), stack);
  });

  Future<void> _setUp() async {
    try {
      await cookies.clearRunCopies();
      await toolchain.deleteOld();
      await toolchain.ensure((s) => setup.value = s);
    } finally {
      setup.value = null;
    }
  }

  static EngineException _asEngineError(Object error) => switch (error) {
    EngineException() => error,
    TimeoutException() => const EngineException('Connection timed out'),
    _ => EngineException('$error'),
  };

  @override
  Future<String> version() async {
    await init();
    final (process, cleanUp) = await _run(const ['--version']);
    final out = outputLines(process.stdout).join();
    unawaited(process.stderr.drain<void>());
    final version = (await out).trim();
    await cleanUp();
    return version;
  }

  @override
  Future<void> update() async {
    await init();
    try {
      await toolchain.update(ytDlp, (s) => setup.value = s);
    } on Object catch (e) {
      throw _asEngineError(e);
    } finally {
      setup.value = null;
    }
  }

  @override
  Future<ProbeResult> probe(String url) async {
    await init();
    final (process, cleanUp) = await _run(probeArgs, url: url);
    _probes.add(process);
    try {
      final out = outputLines(process.stdout).join('\n');
      final err = outputLines(process.stderr).toList();
      final output = await out;
      final errors = await err;
      final code = await process.exitCode;
      if (code != 0) throw EngineException(errorLine(errors, code));
      return parseProbe(url, output);
    } finally {
      _probes.remove(process);
      await cleanUp();
    }
  }

  @override
  Future<void> cancelProbe() async {
    await Future.wait([for (final process in _probes.toList()) kill(process)]);
  }

  /// Starts yt-dlp; [url] always goes after `--`. The second value removes
  /// what was made for this run.
  Future<(Process, Future<void> Function())> _run(
    List<String> options, {
    String? url,
  }) async {
    final cookie = url == null ? null : await cookies.copyForRun();
    Future<void> cleanUp() async {
      if (cookie != null && cookie.existsSync()) await cookie.delete();
    }

    try {
      final process = await start(toolchain.path(ytDlp.executable), [
        ...options,
        '--ignore-config',
        '--encoding',
        'utf-8',
        '--cache-dir',
        '${data.path}/cache',
        '--ffmpeg-location',
        toolchain.path('ffmpeg'),
        '--js-runtimes',
        'deno:${toolchain.path('deno/deno.exe')}',
        if (cookie != null) ...['--cookies', cookie.path],
        if (url != null) ...['--', url],
      ]);
      return (process, cleanUp);
    } on ProcessException catch (e) {
      await cleanUp();
      throw EngineException(e.message);
    }
  }

  @override
  Stream<DownloadEvent> download(DownloadRequest request) {
    if (images case final images? when request.kind == MediaKind.image) {
      return images.download(request);
    }
    final controller = StreamController<DownloadEvent>();
    final task = _Task(controller);
    _tasks[request.id] = task;
    controller.onListen = () => unawaited(_download(request, task));
    return controller.stream;
  }

  Future<void> _download(DownloadRequest request, _Task task) async {
    final id = request.id;
    bool cancelled() => _tasks[id] != task;
    void finish(DownloadEvent event) {
      if (cancelled()) return;
      _tasks.remove(id);
      task.out.add(event);
      unawaited(task.out.close());
    }

    Future<void> Function()? cleanUp;
    try {
      await init();
      if (cancelled()) return;
      final work = _work(id);
      await work.create(recursive: true);
      final (process, done) = await _run([
        ...downloadArgs(request),
        // Shorter than on Android: the whole path must stay below 260.
        '-o',
        outputTemplate(request, bytes: 100),
        '-P',
        work.path,
        '--no-quiet',
        '--print',
        'after_move:$_filePrefix%(filepath)s',
      ], url: request.url);
      cleanUp = done;
      if (cancelled()) return await kill(process);
      task.process = process;
      task.out.add(StageChanged(id, DownloadStage.preparing));

      final parser = ProgressParser(id);
      String? file;
      final out = outputLines(process.stdout).forEach((line) {
        if (line.startsWith(_filePrefix)) {
          file = line.substring(_filePrefix.length);
        } else if (!cancelled()) {
          parser.parse(line).forEach(task.out.add);
        }
      });
      final errors = <String>[];
      final err = outputLines(process.stderr).forEach((line) {
        errors.add(line);
        if (errors.length > 200) errors.removeAt(0);
      });
      await Future.wait([out, err]);
      final code = await process.exitCode;
      if (cancelled()) return;

      final path = file;
      if (code != 0 || path == null) {
        return finish(DownloadFailed(id, errorLine(errors, code)));
      }
      final result = await publishFile(File(path), downloads);
      final size = await result.length();
      await work.delete(recursive: true);
      finish(DownloadCompleted(id, path: result.path, sizeBytes: size));
    } on Object catch (e) {
      finish(DownloadFailed(id, _asEngineError(e).message));
    } finally {
      await cleanUp?.call();
    }
  }

  @override
  Future<void> cancel(String taskId) async {
    await images?.cancel(taskId);
    final task = _tasks.remove(taskId);
    if (task == null) return;
    // Closing a single-subscription stream completes only after it is consumed.
    unawaited(task.out.close());
    if (task.process case final process?) await kill(process);
  }

  /// Ends every child process before the app exits.
  Future<void> shutdown() async {
    await Future.wait([
      ?images?.shutdown(),
      for (final id in _tasks.keys.toList()) cancel(id),
      for (final process in _probes.toList()) kill(process),
    ]);
  }

  @override
  Future<void> discard(String taskId) => _delete(_work(taskId));

  @override
  Future<void> discardAllExcept(Set<String> keep) async {
    final root = Directory('${data.path}/work');
    if (!root.existsSync()) return;
    await for (final entry in root.list()) {
      final id = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (entry is Directory && !keep.contains(id)) await _delete(entry);
    }
  }

  static Future<void> _delete(Directory dir) async {
    try {
      if (dir.existsSync()) await dir.delete(recursive: true);
    } on FileSystemException {
      // A file is still open; removed on a later start.
    }
  }
}
