import 'dart:io';

/// What a direct download needs from the platform.
abstract interface class FileHost {
  /// Where the partial file of a task stays; the engines' `discard` removes it.
  Future<Directory> workDir(String taskId);

  /// Moves a finished file to where the user finds it; returns the location.
  Future<String> publish(File file);

  /// Free bytes where [dir] is, or null if unknown.
  Future<int?> freeSpace(Directory dir);

  /// True if [publish] writes a second copy, which needs room of its own.
  bool get publishCopies;
}
