import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../../core/models/download.dart';
import '../../core/utils/file_name.dart';
import '../download_engine.dart';
import 'file_host.dart';
import 'file_probe.dart';
import 'web_client.dart';

const _noSpace = 'No space left on device';

/// Left free on the drive, so that the system keeps working.
const _reserve = 50 * 1024 * 1024;

/// An answer worth asking again.
class _Again implements Exception {
  const _Again(this.message);

  final String message;
}

class _Job {
  WebSession? session;
  var cancelled = false;
  var started = false;
  final stopped = Completer<void>();
  final done = Completer<void>();
  late final StreamController<DownloadEvent> out;
}

/// Downloads a file as it is, resuming where it stopped.
class FileDownloader {
  FileDownloader({
    required this.host,
    this.web = const WebClient(),
    this.retries = 4,
    this.firstDelay = const Duration(seconds: 1),
  });

  final FileHost host;
  final WebClient web;
  final int retries;

  /// Doubled after every failed attempt.
  final Duration firstDelay;

  final _jobs = <String, _Job>{};

  Stream<DownloadEvent> download(DownloadRequest request) {
    final job = _Job();
    job.out = StreamController<DownloadEvent>(
      onListen: () => unawaited(_run(request, job)),
    );
    _jobs[request.id] = job;
    return job.out.stream;
  }

  /// Stops the task and keeps what is there. False if it is not one of ours.
  Future<bool> cancel(String taskId) async {
    final job = _jobs.remove(taskId);
    if (job == null) return false;
    job.cancelled = true;
    job.stopped.complete();
    job.session?.close();
    // So that a resume does not write to the file beside us.
    if (job.started) await job.done.future;
    // Closing a single-subscription stream completes only after it is consumed.
    unawaited(job.out.close());
    return true;
  }

  Future<void> _run(DownloadRequest request, _Job job) async {
    job.started = true;
    final id = request.id;
    void emit(DownloadEvent event) {
      if (!job.cancelled) job.out.add(event);
    }

    try {
      final work = await host.workDir(id);
      await work.create(recursive: true);
      emit(StageChanged(id, DownloadStage.preparing));
      final part = File('${work.path}/file.part');
      await _fetch(request, job, work, part, emit);
      if (job.cancelled) return;
      final name = safeFileName(
        request.fileName ?? nameFor(Uri.parse(request.url)),
      );
      emit(StageChanged(id, DownloadStage.processing));
      // Its own folder, so that no name collides with our working files.
      final out = await Directory('${work.path}/out').create();
      final file = await part.rename('${out.path}/$name');
      final size = await file.length();
      final String location;
      try {
        location = await host.publish(file);
      } on Object {
        // Back to where the next attempt looks for it.
        if (file.existsSync()) await file.rename(part.path);
        rethrow;
      }
      await work.delete(recursive: true);
      emit(DownloadCompleted(id, path: location, sizeBytes: size));
    } on Object catch (e) {
      emit(DownloadFailed(id, _describe(e)));
    } finally {
      job.done.complete();
      if (!job.cancelled && _jobs[id] == job) {
        _jobs.remove(id);
        unawaited(job.out.close());
      }
    }
  }

  static String _describe(Object error) => switch (error) {
    // The code, not the text: Windows words it in its own language.
    FileSystemException(:final osError?)
        when const {28, 39, 112}.contains(osError.errorCode) =>
      _noSpace,
    _Again(:final message) => message,
    _ => webError(error),
  };

  /// Fills [part], trying again as long as that helps.
  Future<void> _fetch(
    DownloadRequest request,
    _Job job,
    Directory work,
    File part,
    void Function(DownloadEvent) emit,
  ) async {
    var failures = 0;
    var delay = firstDelay;
    while (!job.cancelled) {
      final before = part.existsSync() ? await part.length() : 0;
      final session = await web.open();
      job.session = session;
      try {
        if (job.cancelled) return;
        await _attempt(request, job, session, work, part, emit);
        return;
      } on Object catch (e) {
        if (job.cancelled) return;
        if (e is! _Again &&
            e is! SocketException &&
            e is! HttpException &&
            e is! TimeoutException) {
          rethrow;
        }
        // An attempt that got further does not count against the limit.
        final after = part.existsSync() ? await part.length() : 0;
        if (after > before) {
          failures = 0;
          delay = firstDelay;
        }
        if (failures++ >= retries) rethrow;
      } finally {
        session.close();
      }
      await Future.any([Future<void>.delayed(delay), job.stopped.future]);
      delay *= 2;
    }
  }

  Future<void> _attempt(
    DownloadRequest request,
    _Job job,
    WebSession session,
    Directory work,
    File part,
    void Function(DownloadEvent) emit,
  ) async {
    final meta = File('${work.path}/meta.json');
    final old = await _readMeta(meta);
    var have = part.existsSync() ? await part.length() : 0;
    // Bytes of another address are no use.
    if (old['url'] != request.url) have = 0;

    final response = await session.get(
      Uri.parse(request.url),
      referer: request.referer,
      range: have > 0 ? 'bytes=$have-' : null,
      // The server sends everything if the file has changed meanwhile.
      ifRange: have > 0 ? old['validator'] as String? : null,
    );
    final status = response.status;
    if (status == 416 && have > 0) {
      response.discard();
      if (have == old['total']) return;
      await part.delete();
      throw const _Again('HTTP Error 416');
    }
    if (status == 408 || status == 429 || status >= 500) {
      response.discard();
      throw _Again('HTTP Error $status');
    }
    if (status != 200 && status != 206) {
      response.discard();
      throw EngineException('HTTP Error $status');
    }
    final total = totalSize(response);
    if (status == 206) {
      final from = RegExp(r'bytes (\d+)-')
          .firstMatch(response.header('content-range') ?? '')?[1];
      final changed = old['total'] != null && total != old['total'];
      if (int.tryParse(from ?? '') != have || (have > 0 && changed)) {
        response.discard();
        if (part.existsSync()) await part.delete();
        throw const _Again('The file changed on the server');
      }
    } else {
      have = 0;
    }
    // An expired link often answers with a page saying so.
    final name = request.fileName ?? '';
    if (response.contentType == 'text/html' &&
        !RegExp(r'\.x?html?$', caseSensitive: false).hasMatch(name) &&
        response.header('content-disposition') == null) {
      response.discard();
      throw const EngineException(
        'The server sent a web page instead of the file',
      );
    }
    await _checkSpace(work, have, total);

    final etag = response.header('etag');
    await meta.writeAsString(
      jsonEncode({
        'url': request.url,
        'total': total,
        // A weak tag says nothing about the bytes.
        'validator': etag != null && !etag.startsWith('W/')
            ? etag
            : response.header('last-modified'),
      }),
    );
    await _write(request.id, job, response, part, have, total, emit);
  }

  Future<void> _write(
    String id,
    _Job job,
    WebResponse response,
    File part,
    int have,
    int? total,
    void Function(DownloadEvent) emit,
  ) async {
    emit(StageChanged(id, DownloadStage.downloading));
    final file = await part.open(
      mode: have > 0 ? FileMode.append : FileMode.write,
    );
    var written = have;
    final clock = Stopwatch()..start();
    try {
      await for (final chunk in response.body.timeout(
        const Duration(seconds: 30),
      )) {
        if (job.cancelled) return;
        await file.writeFrom(chunk);
        written += chunk.length;
        if (total != null && total > 0 && clock.elapsedMilliseconds >= 250) {
          emit(ProgressChanged(id, min(1, written / total)));
          clock.reset();
        }
      }
    } finally {
      await file.close();
    }
    if (!job.cancelled && total != null && written < total) {
      throw const _Again('Connection closed before the file was complete');
    }
  }

  Future<void> _checkSpace(Directory work, int have, int? total) async {
    final free = await host.freeSpace(work);
    if (free == null) return;
    final needed = total == null
        ? 0
        : total - have + (host.publishCopies ? total : 0);
    if (free < needed + _reserve) throw const EngineException(_noSpace);
  }

  static Future<Map<String, Object?>> _readMeta(File file) async {
    try {
      if (!file.existsSync()) return const {};
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, Object?> ? json : const {};
    } on FormatException {
      return const {};
    }
  }
}
