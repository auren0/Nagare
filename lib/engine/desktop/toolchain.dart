import 'dart:io';

import '../download_engine.dart';
import 'checksum.dart';
import 'fetcher.dart';

/// A program downloaded from its official release on first run.
class Tool {
  const Tool({
    required this.name,
    required this.url,
    required this.checksums,
    required this.executable,
    this.archiveDir,
  });

  final String name;
  final String url;
  final String checksums;

  /// Path below the bin folder.
  final String executable;

  /// Folder inside the zip with the programs ('' for the root); null if the
  /// download is the program itself.
  final String? archiveDir;

  String get asset => Uri.parse(url).pathSegments.last;
}

const _github = 'https://github.com';
const _ytDlpRelease = '$_github/yt-dlp/yt-dlp/releases/latest/download';
const _ffmpegRelease = '$_github/yt-dlp/FFmpeg-Builds/releases/latest/download';
const _denoRelease = '$_github/denoland/deno/releases/latest/download';
// The shared build is half the size of the static one.
const _ffmpeg = 'ffmpeg-master-latest-win64-gpl-shared';
const _deno = 'deno-x86_64-pc-windows-msvc.zip';

const ytDlp = Tool(
  name: 'yt-dlp',
  url: '$_ytDlpRelease/yt-dlp.exe',
  checksums: '$_ytDlpRelease/SHA2-256SUMS',
  executable: 'yt-dlp.exe',
);

const windowsTools = [
  ytDlp,
  Tool(
    name: 'ffmpeg',
    url: '$_ffmpegRelease/$_ffmpeg.zip',
    checksums: '$_ffmpegRelease/checksums.sha256',
    executable: 'ffmpeg/ffmpeg.exe',
    archiveDir: '$_ffmpeg/bin',
  ),
  Tool(
    name: 'deno',
    url: '$_denoRelease/$_deno',
    checksums: '$_denoRelease/$_deno.sha256sum',
    executable: 'deno/deno.exe',
    archiveDir: '',
  ),
];

typedef Extract = Future<void> Function(File zip, Directory target);

/// Windows has its own tar, which also reads zip files.
Future<void> extractWithTar(File zip, Directory target) async {
  final tar = '${Platform.environment['SystemRoot']}\\System32\\tar.exe';
  final result = await Process.run(tar, ['-xf', zip.path, '-C', target.path]);
  if (result.exitCode != 0) {
    throw EngineException('Cannot unpack ${zip.uri.pathSegments.last}');
  }
}

class Toolchain {
  Toolchain(
    this.bin, {
    required this.fetcher,
    this.tools = windowsTools,
    this.extract = extractWithTar,
  });

  final Directory bin;
  final Fetcher fetcher;
  final List<Tool> tools;
  final Extract extract;

  String path(String relative) => '${bin.path}/$relative';

  /// Installs what is missing.
  Future<void> ensure(void Function(EngineSetup) report) async {
    for (final tool in tools) {
      if (File(path(tool.executable)).existsSync()) continue;
      await _install(tool, await _checksum(tool), report);
    }
  }

  /// Downloads [tool] again if its release has changed.
  Future<void> update(Tool tool, void Function(EngineSetup) report) async {
    final expected = await _checksum(tool);
    final current = File(path(tool.executable));
    if (current.existsSync() && await sha256Of(current) == expected) return;
    await _install(tool, expected, report);
  }

  Future<String> _checksum(Tool tool) async {
    final text = await fetcher.text(Uri.parse(tool.checksums));
    return findChecksum(text, tool.asset) ??
        (throw EngineException('No checksum for ${tool.asset}'));
  }

  /// Nothing reaches the bin folder before its checksum is verified.
  Future<void> _install(
    Tool tool,
    String expected,
    void Function(EngineSetup) report,
  ) async {
    final temp = Directory(path('tmp-${tool.name}'));
    if (temp.existsSync()) await temp.delete(recursive: true);
    await temp.create(recursive: true);
    try {
      final download = File('${temp.path}/${tool.asset}');
      var percent = -1;
      report(EngineSetup(tool.name));
      await fetcher.file(Uri.parse(tool.url), download, (fraction) {
        if (fraction == null || (fraction * 100).floor() == percent) return;
        percent = (fraction * 100).floor();
        report(EngineSetup(tool.name, fraction));
      });
      if (await sha256Of(download) != expected) {
        throw EngineException('Checksum mismatch for ${tool.asset}');
      }
      final inside = tool.archiveDir;
      if (inside == null) {
        await _replace(download, File(path(tool.executable)));
      } else {
        final unpacked = Directory('${temp.path}/unpacked');
        await unpacked.create();
        await extract(download, unpacked);
        final target = File(path(tool.executable)).parent;
        if (target.existsSync()) await target.delete(recursive: true);
        await Directory('${unpacked.path}/$inside').rename(target.path);
      }
    } finally {
      if (temp.existsSync()) await temp.delete(recursive: true);
    }
  }

  /// A running program cannot be overwritten on Windows, only renamed.
  Future<void> _replace(File source, File target) async {
    if (target.existsSync()) {
      final old = await target.rename(
        '${target.path}.old-${DateTime.now().millisecondsSinceEpoch}',
      );
      await source.rename(target.path);
      try {
        await old.delete();
      } on FileSystemException {
        // Still running; removed on a later start.
      }
    } else {
      await source.rename(target.path);
    }
  }

  Future<void> deleteOld() async {
    if (!bin.existsSync()) return;
    await for (final file in bin.list()) {
      if (!file.path.contains('.exe.old-')) continue;
      try {
        await file.delete();
      } on FileSystemException {
        // Still running.
      }
    }
  }
}
