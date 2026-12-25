import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../core/models/download.dart';
import '../core/models/media.dart';

part 'database.g.dart';

/// The queue. Rows keep their rowid on update, which is the queue order.
@DataClassName('TaskRow')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get url => text()();
  TextColumn get title => text()();
  TextColumn get kind => textEnum<MediaKind>()();
  IntColumn get maxHeight => integer().nullable()();

  /// Language codes joined with commas.
  TextColumn get subtitles => text()();
  TextColumn get uploader => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();
  TextColumn get status => textEnum<TaskStatus>()();
  RealColumn get progress => real()();
  TextColumn get error => text().nullable()();
  TextColumn get path => text().nullable()();
  TextColumn get playlistId => text().nullable()();
  TextColumn get playlistTitle => text().nullable()();
  TextColumn get referer => text().nullable()();
  TextColumn get fileName => text().nullable()();
  BoolColumn get direct => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LibraryRow')
class LibraryEntries extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get kind => textEnum<MediaKind>()();
  DateTimeColumn get addedAt => dateTime()();
  TextColumn get uploader => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get sizeBytes => integer().nullable()();
  TextColumn get path => text().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();
  TextColumn get source => text().nullable()();
  IntColumn get resolution => integer().nullable()();
  TextColumn get format => text().nullable()();

  /// The title was typed by the user and is shown as it is.
  BoolColumn get renamed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Tasks, LibraryEntries, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'nagare',
              // Not the user's Documents folder on desktop.
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(libraryEntries, libraryEntries.resolution);
        await m.addColumn(libraryEntries, libraryEntries.format);
      }
      if (from < 3) {
        await m.addColumn(tasks, tasks.playlistId);
        await m.addColumn(tasks, tasks.playlistTitle);
        await m.addColumn(libraryEntries, libraryEntries.renamed);
      }
      if (from < 4) {
        await m.addColumn(tasks, tasks.referer);
        await m.addColumn(tasks, tasks.fileName);
        await m.addColumn(tasks, tasks.direct);
      }
    },
  );
}
