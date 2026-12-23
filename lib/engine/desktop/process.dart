import 'dart:convert';
import 'dart:io';

typedef ProcessStarter = Future<Process> Function(
  String executable,
  List<String> arguments,
);

/// Ends the process and its children: yt-dlp.exe runs Python, ffmpeg and deno
/// below itself.
Future<void> killTree(Process process) async {
  final taskkill =
      '${Platform.environment['SystemRoot']}\\System32\\taskkill.exe';
  await Process.run(taskkill, ['/T', '/F', '/PID', '${process.pid}']);
  await process.exitCode;
}

Stream<String> outputLines(Stream<List<int>> output) => output
    .transform(const Utf8Decoder(allowMalformed: true))
    .transform(const LineSplitter());

/// The `ERROR:` line of yt-dlp output, without warnings and tracebacks.
String errorLine(List<String> stderr, int exitCode) {
  final lines = [
    for (final line in stderr)
      if (line.trim().isNotEmpty) line.trim(),
  ];
  if (lines.isEmpty) return 'yt-dlp exited with code $exitCode';
  final start = lines.lastIndexWhere((l) => l.startsWith('ERROR:'));
  // Some errors put the text on the lines after the prefix.
  final text = lines.sublist(start < 0 ? 0 : start).join(' ');
  return text.replaceFirst('ERROR:', '').trim();
}
