import '../../data/settings_store.dart';

const _margin = Duration(seconds: 5);

/// Where each file was left, so that it can continue from there.
class PlaybackPositions {
  PlaybackPositions(this._settings);

  final SettingsStore _settings;

  Duration read(String id) => Duration(
    seconds: int.tryParse(_settings.read(_key(id)) ?? '') ?? 0,
  );

  /// Forgets the place near the start and near the end.
  void save(String id, Duration position, Duration duration) {
    if (duration == Duration.zero || position == Duration.zero) return;
    final keep =
        position >= _margin &&
        duration - position > _margin &&
        position < duration * 0.95;
    _settings.write(_key(id), keep ? '${position.inSeconds}' : null);
  }

  void clear(String id) => _settings.write(_key(id), null);

  String _key(String id) => 'position.$id';
}
