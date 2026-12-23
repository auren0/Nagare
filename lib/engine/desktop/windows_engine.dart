import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'cookie_store.dart';
import 'desktop_actions.dart';
import 'desktop_engine.dart';
import 'fetcher.dart';
import 'gallery_dl.dart';
import 'toolchain.dart';

/// The desktop engine in its real folders. Tools, partial files and cookies go
/// to %LOCALAPPDATA%, finished files to Downloads\Nagare.
Future<(DesktopDownloadEngine, DesktopActions)> createWindowsEngine() async {
  final data = await getApplicationCacheDirectory();
  final downloads = await getDownloadsDirectory();
  final cookies = CookieStore(data);
  final bin = Directory('${data.path}\\bin');
  final target = Directory('${downloads?.path ?? data.path}\\Nagare');
  final fetcher = HttpFetcher();
  final engine = DesktopDownloadEngine(
    toolchain: Toolchain(bin, fetcher: fetcher),
    data: data,
    downloads: target,
    cookies: cookies,
  );
  engine.images = GalleryDl(
    bin: bin,
    data: data,
    downloads: target,
    cookies: cookies,
    fetcher: fetcher,
    report: (setup) => engine.setup.value = setup,
  );
  // yt-dlp would go on downloading after the window is closed.
  AppLifecycleListener(
    onExitRequested: () async {
      await engine.shutdown();
      return AppExitResponse.exit;
    },
  );
  return (engine, DesktopActions(cookies));
}
