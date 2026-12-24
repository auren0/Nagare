import 'dart:async';

import '../../core/models/download.dart';
import '../../core/utils/eta.dart';

/// The estimates of the running downloads and of their playlists.
class QueueEta {
  QueueEta(this._onStall);

  final void Function(String id) _onStall;

  static const _stall = Duration(seconds: 15);

  final _tasks = <String, EtaEstimator>{};
  final _stalls = <String, Timer>{};
  final _playlists = <String, ({Set<String> ids, EtaEstimator estimator})>{};
  final _totals = <String, Duration?>{};

  Duration? playlist(String id) => _totals[id];

  /// [task] reached [fraction]; [tasks] is the whole queue before that.
  Duration? add(DownloadTask task, double fraction, List<DownloadTask> tasks) {
    final now = DateTime.now();
    final id = task.id;
    final eta = (_tasks[id] ??= EtaEstimator()).add(fraction, now);
    _stalls.remove(id)?.cancel();
    if (eta != null) {
      _stalls[id] = Timer(_stall, () {
        _tasks[id]?.reset();
        _totals.remove(task.request.playlistId);
        _onStall(id);
      });
    }
    if (task.request.playlistId case final playlist?) {
      _addToPlaylist(playlist, id, fraction, tasks, now);
    }
    return eta;
  }

  /// A playlist is measured as one: the mean progress of what is downloading
  /// or done. Entries are taken to be of one size; the queued ones have none.
  void _addToPlaylist(
    String playlist,
    String current,
    double fraction,
    List<DownloadTask> tasks,
    DateTime now,
  ) {
    final counted = [
      for (final t in tasks)
        if (t.request.playlistId == playlist &&
            (t.isActive || t.status == TaskStatus.done))
          t,
    ];
    final ids = {for (final t in counted) t.id};
    var entry = _playlists[playlist];
    // Another set of entries is another sum: start over.
    if (entry == null ||
        entry.ids.length != ids.length ||
        !entry.ids.containsAll(ids)) {
      entry = (ids: ids, estimator: EtaEstimator());
      _playlists[playlist] = entry;
    }
    final sum = counted.fold(
      0.0,
      (sum, t) => sum + (t.id == current ? fraction : t.progress),
    );
    _totals[playlist] = entry.estimator.add(sum / counted.length, now);
  }

  /// The download stopped.
  void drop(String id) {
    _tasks.remove(id);
    _stalls.remove(id)?.cancel();
  }

  void dispose() {
    for (final timer in _stalls.values) {
      timer.cancel();
    }
  }
}
