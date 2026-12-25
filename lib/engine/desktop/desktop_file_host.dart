import 'dart:io';

import '../direct/file_host.dart';
import 'disk_space.dart';
import 'publish.dart';

/// Direct downloads share the work folders of yt-dlp and go to the same place.
class DesktopFileHost implements FileHost {
  DesktopFileHost({required this.data, required this.downloads});

  final Directory data;
  final Directory downloads;

  @override
  bool get publishCopies => false;

  @override
  Future<Directory> workDir(String taskId) async =>
      Directory('${data.path}/work/$taskId');

  @override
  Future<String> publish(File file) async {
    final result = await publishFile(file, downloads);
    await _markAsDownloaded(result);
    return result.path;
  }

  /// The mark browsers leave: Windows then warns before running the file.
  static Future<void> _markAsDownloaded(File file) async {
    try {
      await File('${file.path}:Zone.Identifier')
          .writeAsString('[ZoneTransfer]\r\nZoneId=3\r\n');
    } on FileSystemException {
      // Only NTFS keeps such marks.
    }
  }

  @override
  Future<int?> freeSpace(Directory dir) async => freeBytes(dir.path);
}
