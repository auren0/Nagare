import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Device features next to the download engine: cookies and opening files.
abstract interface class PlatformActions {
  /// Lets the user pick a Netscape cookies.txt. False if cancelled.
  Future<bool> importCookies();

  Future<bool> hasCookies();

  Future<void> deleteCookies();

  /// Opens a downloaded file in another app.
  Future<void> openFile(String path);

  /// Shows where a file is, without opening it.
  Future<void> showInFolder(String path);

  /// Deletes a downloaded file (to the Recycle Bin on Windows). A file that
  /// is already gone counts as deleted. False if the user refused.
  Future<bool> deleteFile(String path);

  /// Those of [paths] that have no file any more.
  Future<Set<String>> missingFiles(List<String> paths);

  /// Wallpaper colors as ARGB by role name; empty if the system has none.
  Future<Map<String, int>> systemColors({required bool dark});
}

/// Null where the platform does not support them yet.
final platformActionsProvider = Provider<PlatformActions?>((ref) => null);
