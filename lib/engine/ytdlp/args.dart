import '../../core/models/download.dart';
import '../../core/models/media.dart';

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

List<String> downloadArgs(DownloadRequest request) {
  // "lang" keeps the original audio track; h264/aac in mp4 plays everywhere.
  final height = request.maxHeight;
  final resolution = height == null ? 'res' : 'res:$height';
  return [
    '--no-playlist',
    '--no-mtime',
    '--windows-filenames',
    '-o',
    '%(title).150B [%(id)s].%(ext)s',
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
      // gallery-dl takes these.
      MediaKind.image => const [],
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
