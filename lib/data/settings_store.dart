import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// Key-value settings, loaded once so that reads are synchronous.
class SettingsStore {
  SettingsStore([Map<String, String>? values, this._db])
    : _values = values ?? {};

  static Future<SettingsStore> open(AppDatabase db) async {
    final rows = await db.select(db.settings).get();
    return SettingsStore({for (final row in rows) row.key: row.value}, db);
  }

  final Map<String, String> _values;
  final AppDatabase? _db;

  String? read(String key) => _values[key];

  /// Null removes the setting.
  void write(String key, String? value) {
    final db = _db;
    if (value == null) {
      _values.remove(key);
      if (db == null) return;
      unawaited((db.delete(db.settings)..where((t) => t.key.equals(key))).go());
    } else {
      _values[key] = value;
      if (db == null) return;
      final row = SettingRow(key: key, value: value);
      unawaited(db.into(db.settings).insertOnConflictUpdate(row));
    }
  }
}

final settingsStoreProvider = Provider<SettingsStore>((ref) => SettingsStore());
