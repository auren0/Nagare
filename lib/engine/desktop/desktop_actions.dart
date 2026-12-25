import 'dart:io';

import 'package:file_selector/file_selector.dart' as selector;
import 'package:url_launcher/url_launcher.dart';

import '../download_engine.dart';
import '../platform_actions.dart';
import 'accent_color.dart';
import 'cookie_store.dart';
import 'recycle_bin.dart';

class DesktopActions implements PlatformActions {
  DesktopActions(this._cookies, {this.recycle = recycleFile});

  final CookieStore _cookies;
  final bool Function(String) recycle;

  @override
  Future<bool> deleteFile(String path) async {
    if (!File(path).existsSync()) return true;
    if (!recycle(path)) {
      throw const EngineException('Could not move the file to the Recycle Bin');
    }
    return true;
  }

  @override
  Future<Set<String>> missingFiles(List<String> paths) async => {
    for (final path in paths)
      if (!await File(path).exists()) path,
  };

  @override
  Future<bool> importCookies() async {
    final picked = await selector.openFile(
      acceptedTypeGroups: const [
        selector.XTypeGroup(label: 'cookies.txt', extensions: ['txt']),
      ],
    );
    if (picked == null) return false;
    await _cookies.import(File(picked.path));
    return true;
  }

  @override
  Future<bool> hasCookies() async => _cookies.exists;

  @override
  Future<void> deleteCookies() => _cookies.delete();

  /// Opens with the program Windows has for this file type.
  @override
  Future<void> openFile(String path) async {
    if (!File(path).existsSync()) {
      throw const EngineException('The file no longer exists');
    }
    if (!await launchUrl(Uri.file(path, windows: true))) {
      throw const EngineException('No app can open this file');
    }
  }

  @override
  Future<void> showInFolder(String path) async {
    if (!File(path).existsSync()) {
      throw const EngineException('The file no longer exists');
    }
    try {
      await Process.start('explorer.exe', ['/select,', path]);
    } on ProcessException catch (e) {
      throw EngineException(e.message);
    }
  }

  /// The accent color seeds both schemes.
  @override
  Future<Map<String, int>> systemColors({required bool dark}) async => {
    'seed': ?await readAccentColor(),
  };
}
