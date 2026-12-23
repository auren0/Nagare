import 'dart:io';

/// Moves a finished file into [folder] without replacing anything there.
Future<File> publishFile(File source, Directory folder) async {
  await folder.create(recursive: true);
  final name = source.uri.pathSegments.last;
  final dot = name.lastIndexOf('.');
  final stem = dot < 0 ? name : name.substring(0, dot);
  final extension = dot < 0 ? '' : name.substring(dot);
  var target = File('${folder.path}${Platform.pathSeparator}$name');
  for (var n = 2; target.existsSync(); n++) {
    target = File(
      '${folder.path}${Platform.pathSeparator}$stem ($n)$extension',
    );
  }
  try {
    return await source.rename(target.path);
  } on FileSystemException {
    // Another drive.
    final copy = await source.copy(target.path);
    await source.delete();
    return copy;
  }
}
