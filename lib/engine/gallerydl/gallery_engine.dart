import 'dart:async';
import 'dart:io';

import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../desktop/process.dart';
import '../download_engine.dart';
import '../image_engine.dart';
import 'gallery_parser.dart';

/// Most pictures taken from one link, so a whole board cannot run away.
const _range = '1-50';

/// gallery-dl (GPL-2.0-only) run as a separate program. It is not shipped with
/// the app: the user turns it on, and it comes from its official release.
/// The platforms differ in how it is fetched, started and published.
abstract class GalleryEngine implements ImageEngine {
  /// Starts the program with [arguments].
  Future<Process> launch(List<String> arguments);

  Future<void> stop(Process process);

  /// A throwaway copy of the imported cookies, or null.
  Future<File?> copyCookies();

  Future<Directory> workDir(String taskId);

  /// Moves a finished file to where the user finds it.
  Future<({String path, int sizeBytes})> publish(File file);

  /// A null process is a task that has not started one yet.
  final _tasks = <String, (StreamController<DownloadEvent>, Process?)>{};
  final _probes = <Process>{};

  /// Runs the program; [url] always goes after `--`.
  Future<(Process, Future<void> Function())> _run(
    List<String> options,
    String url,
  ) async {
    final cookie = await copyCookies();
    Future<void> cleanUp() async {
      if (cookie != null && cookie.existsSync()) await cookie.delete();
    }

    try {
      final process = await launch([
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

  @override
  Future<void> cancelProbe() async {
    await Future.wait([for (final process in _probes.toList()) stop(process)]);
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
      final work = await workDir(id);
      await work.create(recursive: true);
      final (process, done) = await _run([
        '-D',
        work.path,
        // Short names: the whole path must stay below 260 on Windows.
        '-f',
        '{category}_{filename[:80]}{num:?_//}.{extension}',
        '--filter',
        'extension in (${imageExtensions.map((e) => "'$e'").join(', ')})',
      ], request.url);
      cleanUp = done;
      if (cancelled()) return await stop(process);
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
        saved.add(await publish(file));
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
    // The warning before the error often holds the reason (HTTP status).
    final lines = [
      for (final line in stderr)
        if (line.contains('[error]') || line.contains('[warning]')) line.trim(),
    ];
    return lines.isEmpty
        ? 'gallery-dl exited with code $exitCode'
        : lines.skip(lines.length > 3 ? lines.length - 3 : 0).join('\n');
  }

  Future<void> cancel(String taskId) async {
    final task = _tasks.remove(taskId);
    if (task == null) return;
    // Closing a single-subscription stream completes only after it is consumed.
    unawaited(task.$1.close());
    if (task.$2 case final process?) await stop(process);
  }

  /// Ends every child process before the app exits.
  Future<void> shutdown() async {
    await Future.wait([
      for (final id in _tasks.keys.toList()) cancel(id),
      for (final process in _probes.toList()) stop(process),
    ]);
  }
}
