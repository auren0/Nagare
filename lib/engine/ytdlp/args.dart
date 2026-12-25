import '../../core/models/download.dart';
import '../../core/models/media.dart';
import '../../core/utils/file_name.dart';

/// yt-dlp options shared by the engines. Paths, cookies and the URL are added
/// by the engine that runs the process.
const probeArgs = [
  '-J',
  '--flat-playlist',
  '--no-playlist',
  // A silent server must not use up the whole time limit of a probe.
  '--socket-timeout',
  '15',
];

/// Prefix of the output lines our templates produce, see `ProgressParser`.
const outputPrefix = 'NGR|';

/// The `-o` template: the video's title, or the name the request asks for.
/// [bytes] limits the title.
String outputTemplate(DownloadRequest request, {required int bytes}) {
  final name = request.fileName;
  final stem = name == null
      ? '%(title).${bytes}B'
      // A percent sign would start a field of the template.
      : safeFileName(name, fallback: 'video').replaceAll('%', '%%');
  return '$stem [%(id).40B].%(ext)s';
}

List<String> downloadArgs(DownloadRequest request) {
  // "lang" keeps the original audio track; h264/aac in mp4 plays everywhere.
  final height = request.maxHeight;
  final resolution = height == null ? 'res' : 'res:$height';
  return [
    '--no-playlist',
    '--no-mtime',
    '--windows-filenames',
    '-o',
    outputTemplate(request, bytes: 150),
    if (request.referer case final referer?) ...['--referer', referer],
    ...switch (request.kind) {
      MediaKind.video => [
        '-S',
        'lang,$resolution,fps,vcodec:h264,acodec:aac',
        '--merge-output-format',
        'mp4/mkv',
      ],
      MediaKind.audio => [
        '-f',
        'ba/b',
        '-S',
        'lang,acodec:aac',
        '-x',
        '--audio-format',
        'm4a',
      ],
      // gallery-dl takes these, and our own downloader the plain files.
      MediaKind.image || MediaKind.file => const [],
    },
    // Into the file itself, so that they travel with it.
    if (request.subtitles.isNotEmpty) ...[
      '--write-subs',
      '--write-auto-subs',
      '--sub-langs',
      request.subtitles.join(','),
      '--embed-subs',
    ],
    '--newline',
    '--progress',
    '--progress-delta',
    '0.3',
    '--progress-template',
    'download:${outputPrefix}P|%(info.format_id)s|'
        '%(progress.downloaded_bytes)s|'
        '%(progress.total_bytes,progress.total_bytes_estimate)s',
    '--progress-template',
    'postprocess:${outputPrefix}PP',
    '--print',
    'before_dl:${outputPrefix}F|'
        '%(requested_formats.:.{format_id,filesize,filesize_approx})j',
    '--print',
    'before_dl:${outputPrefix}M|%(width)s|%(height)s|%(ext)s',
  ];
}
