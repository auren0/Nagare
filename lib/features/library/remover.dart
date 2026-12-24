import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library_repository.dart';
import '../../data/settings_store.dart';
import '../../engine/download_engine.dart';
import '../../engine/platform_actions.dart';
import '../player/playback_positions.dart';
import '../player/playback_session.dart';
import '../queue/providers.dart';

/// Removes downloads from the app and, if asked, from the device.
class DownloadRemover {
  DownloadRemover(this._ref);

  final Ref _ref;

  /// [ids] are ids of library files or of queue tasks. Returns how many files
  /// could not be deleted; those stay in the list.
  Future<int> remove(Set<String> ids, {required bool files}) async {
    final actions = _ref.read(platformActionsProvider);
    final repository = _ref.read(libraryRepositoryProvider);
    final items = await repository.all();
    final queue = _ref.read(queueProvider.notifier);
    final positions = PlaybackPositions(_ref.read(settingsStoreProvider));
    var failed = 0;
    for (final id in ids) {
      final item = items.where((item) => item.id == id).firstOrNull;
      final task = _ref
          .read(queueProvider)
          .where((task) => task.id == id)
          .firstOrNull;
      final path = item?.path ?? task?.path;
      // Windows cannot recycle a file the player still holds.
      if (_ref.read(playbackSessionProvider)?.id == id) {
        await _ref.read(playbackSessionProvider.notifier).close();
      }
      if (files && path != null && actions != null) {
        try {
          if (!await actions.deleteFile(path)) {
            failed++;
            continue;
          }
        } on EngineException {
          failed++;
          continue;
        }
        // A picture is its own preview.
        await FileImage(File(path)).evict();
      }
      await repository.remove(id);
      positions.clear(id);
      // Also stops an unfinished download and deletes its partial files.
      if (task != null) await queue.remove(id);
    }
    return failed;
  }
}

final downloadRemoverProvider = Provider<DownloadRemover>(DownloadRemover.new);
