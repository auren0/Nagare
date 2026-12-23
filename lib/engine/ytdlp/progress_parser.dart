import 'dart:convert';
import 'dart:math';

import '../../core/models/download.dart';
import 'args.dart';

/// Turns the templated yt-dlp lines of one download into events. A merged
/// download has several files; their progress is weighted by size.
class ProgressParser {
  ProgressParser(this.taskId);

  final String taskId;

  /// Format id to size in bytes, empty for a single file.
  var _sizes = <String, double>{};
  final _done = <String, double>{};
  DownloadStage? _stage;
  double _fraction = 0;

  List<DownloadEvent> parse(String line) {
    if (!line.startsWith(outputPrefix)) return const [];
    final parts = line.substring(outputPrefix.length).split('|');
    switch (parts.first) {
      case 'F':
        _sizes = _parseSizes(line.substring(outputPrefix.length + 2));
      case 'M' when parts.length == 4:
        // "res" as yt-dlp counts it: the smaller side. "NA" if unknown.
        final sides = [
          for (final side in parts.sublist(1, 3)) ?int.tryParse(side),
        ];
        return [
          MediaFound(
            taskId,
            resolution: sides.isEmpty ? null : sides.reduce(min),
            format: parts[3] == 'NA' ? null : parts[3],
          ),
        ];
      case 'PP':
        return _enter(DownloadStage.processing);
      case 'P' when parts.length == 4:
        final downloaded = double.tryParse(parts[2]);
        final total = double.tryParse(parts[3]);
        final events = _enter(DownloadStage.downloading);
        if (downloaded == null || total == null || total <= 0) return events;
        _done[parts[1]] = (downloaded / total).clamp(0, 1);
        final fraction = _overall(parts[1]);
        if (fraction <= _fraction) return events;
        _fraction = fraction;
        return [...events, ProgressChanged(taskId, fraction)];
    }
    return const [];
  }

  List<DownloadEvent> _enter(DownloadStage stage) {
    if (_stage == stage) return [];
    _stage = stage;
    return [StageChanged(taskId, stage)];
  }

  double _overall(String current) {
    final total = _sizes.values.fold<double>(0, (a, b) => a + b);
    if (!_sizes.containsKey(current) || total <= 0) return _done[current]!;
    var sum = 0.0;
    for (final MapEntry(key: id, value: size) in _sizes.entries) {
      sum += size * (_done[id] ?? 0);
    }
    return sum / total;
  }

  static Map<String, double> _parseSizes(String json) {
    Object? formats;
    try {
      formats = jsonDecode(json);
    } on FormatException {
      return {}; // "NA" when there is only one file.
    }
    if (formats is! List) return {};
    final sizes = <String, double?>{
      for (final f in formats.whereType<Map<String, dynamic>>())
        '${f['format_id']}': ((f['filesize'] ?? f['filesize_approx']) as num?)
            ?.toDouble(),
    };
    // Without all sizes, weigh the files equally.
    final known = !sizes.values.contains(null);
    return {for (final e in sizes.entries) e.key: known ? e.value! : 1};
  }
}
