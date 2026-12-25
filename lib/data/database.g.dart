// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MediaKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MediaKind>($TasksTable.$converterkind);
  static const VerificationMeta _maxHeightMeta = const VerificationMeta(
    'maxHeight',
  );
  @override
  late final GeneratedColumn<int> maxHeight = GeneratedColumn<int>(
    'max_height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtitlesMeta = const VerificationMeta(
    'subtitles',
  );
  @override
  late final GeneratedColumn<String> subtitles = GeneratedColumn<String>(
    'subtitles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploaderMeta = const VerificationMeta(
    'uploader',
  );
  @override
  late final GeneratedColumn<String> uploader = GeneratedColumn<String>(
    'uploader',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TaskStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TaskStatus>($TasksTable.$converterstatus);
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playlistTitleMeta = const VerificationMeta(
    'playlistTitle',
  );
  @override
  late final GeneratedColumn<String> playlistTitle = GeneratedColumn<String>(
    'playlist_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refererMeta = const VerificationMeta(
    'referer',
  );
  @override
  late final GeneratedColumn<String> referer = GeneratedColumn<String>(
    'referer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _directMeta = const VerificationMeta('direct');
  @override
  late final GeneratedColumn<bool> direct = GeneratedColumn<bool>(
    'direct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("direct" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    url,
    title,
    kind,
    maxHeight,
    subtitles,
    uploader,
    durationMs,
    thumbnailUrl,
    status,
    progress,
    error,
    path,
    playlistId,
    playlistTitle,
    referer,
    fileName,
    direct,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('max_height')) {
      context.handle(
        _maxHeightMeta,
        maxHeight.isAcceptableOrUnknown(data['max_height']!, _maxHeightMeta),
      );
    }
    if (data.containsKey('subtitles')) {
      context.handle(
        _subtitlesMeta,
        subtitles.isAcceptableOrUnknown(data['subtitles']!, _subtitlesMeta),
      );
    } else if (isInserting) {
      context.missing(_subtitlesMeta);
    }
    if (data.containsKey('uploader')) {
      context.handle(
        _uploaderMeta,
        uploader.isAcceptableOrUnknown(data['uploader']!, _uploaderMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    }
    if (data.containsKey('playlist_title')) {
      context.handle(
        _playlistTitleMeta,
        playlistTitle.isAcceptableOrUnknown(
          data['playlist_title']!,
          _playlistTitleMeta,
        ),
      );
    }
    if (data.containsKey('referer')) {
      context.handle(
        _refererMeta,
        referer.isAcceptableOrUnknown(data['referer']!, _refererMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    }
    if (data.containsKey('direct')) {
      context.handle(
        _directMeta,
        direct.isAcceptableOrUnknown(data['direct']!, _directMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: $TasksTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      maxHeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_height'],
      ),
      subtitles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitles'],
      )!,
      uploader: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uploader'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      ),
      status: $TasksTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      ),
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      ),
      playlistTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_title'],
      ),
      referer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referer'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      ),
      direct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}direct'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MediaKind, String, String> $converterkind =
      const EnumNameConverter<MediaKind>(MediaKind.values);
  static JsonTypeConverter2<TaskStatus, String, String> $converterstatus =
      const EnumNameConverter<TaskStatus>(TaskStatus.values);
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  final String id;
  final String url;
  final String title;
  final MediaKind kind;
  final int? maxHeight;

  /// Language codes joined with commas.
  final String subtitles;
  final String? uploader;
  final int? durationMs;
  final String? thumbnailUrl;
  final TaskStatus status;
  final double progress;
  final String? error;
  final String? path;
  final String? playlistId;
  final String? playlistTitle;
  final String? referer;
  final String? fileName;
  final bool direct;
  const TaskRow({
    required this.id,
    required this.url,
    required this.title,
    required this.kind,
    this.maxHeight,
    required this.subtitles,
    this.uploader,
    this.durationMs,
    this.thumbnailUrl,
    required this.status,
    required this.progress,
    this.error,
    this.path,
    this.playlistId,
    this.playlistTitle,
    this.referer,
    this.fileName,
    required this.direct,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['url'] = Variable<String>(url);
    map['title'] = Variable<String>(title);
    {
      map['kind'] = Variable<String>($TasksTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || maxHeight != null) {
      map['max_height'] = Variable<int>(maxHeight);
    }
    map['subtitles'] = Variable<String>(subtitles);
    if (!nullToAbsent || uploader != null) {
      map['uploader'] = Variable<String>(uploader);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status),
      );
    }
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    if (!nullToAbsent || path != null) {
      map['path'] = Variable<String>(path);
    }
    if (!nullToAbsent || playlistId != null) {
      map['playlist_id'] = Variable<String>(playlistId);
    }
    if (!nullToAbsent || playlistTitle != null) {
      map['playlist_title'] = Variable<String>(playlistTitle);
    }
    if (!nullToAbsent || referer != null) {
      map['referer'] = Variable<String>(referer);
    }
    if (!nullToAbsent || fileName != null) {
      map['file_name'] = Variable<String>(fileName);
    }
    map['direct'] = Variable<bool>(direct);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      url: Value(url),
      title: Value(title),
      kind: Value(kind),
      maxHeight: maxHeight == null && nullToAbsent
          ? const Value.absent()
          : Value(maxHeight),
      subtitles: Value(subtitles),
      uploader: uploader == null && nullToAbsent
          ? const Value.absent()
          : Value(uploader),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailUrl),
      status: Value(status),
      progress: Value(progress),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      path: path == null && nullToAbsent ? const Value.absent() : Value(path),
      playlistId: playlistId == null && nullToAbsent
          ? const Value.absent()
          : Value(playlistId),
      playlistTitle: playlistTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(playlistTitle),
      referer: referer == null && nullToAbsent
          ? const Value.absent()
          : Value(referer),
      fileName: fileName == null && nullToAbsent
          ? const Value.absent()
          : Value(fileName),
      direct: Value(direct),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<String>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      title: serializer.fromJson<String>(json['title']),
      kind: $TasksTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      maxHeight: serializer.fromJson<int?>(json['maxHeight']),
      subtitles: serializer.fromJson<String>(json['subtitles']),
      uploader: serializer.fromJson<String?>(json['uploader']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnailUrl']),
      status: $TasksTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      progress: serializer.fromJson<double>(json['progress']),
      error: serializer.fromJson<String?>(json['error']),
      path: serializer.fromJson<String?>(json['path']),
      playlistId: serializer.fromJson<String?>(json['playlistId']),
      playlistTitle: serializer.fromJson<String?>(json['playlistTitle']),
      referer: serializer.fromJson<String?>(json['referer']),
      fileName: serializer.fromJson<String?>(json['fileName']),
      direct: serializer.fromJson<bool>(json['direct']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'url': serializer.toJson<String>(url),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(
        $TasksTable.$converterkind.toJson(kind),
      ),
      'maxHeight': serializer.toJson<int?>(maxHeight),
      'subtitles': serializer.toJson<String>(subtitles),
      'uploader': serializer.toJson<String?>(uploader),
      'durationMs': serializer.toJson<int?>(durationMs),
      'thumbnailUrl': serializer.toJson<String?>(thumbnailUrl),
      'status': serializer.toJson<String>(
        $TasksTable.$converterstatus.toJson(status),
      ),
      'progress': serializer.toJson<double>(progress),
      'error': serializer.toJson<String?>(error),
      'path': serializer.toJson<String?>(path),
      'playlistId': serializer.toJson<String?>(playlistId),
      'playlistTitle': serializer.toJson<String?>(playlistTitle),
      'referer': serializer.toJson<String?>(referer),
      'fileName': serializer.toJson<String?>(fileName),
      'direct': serializer.toJson<bool>(direct),
    };
  }

  TaskRow copyWith({
    String? id,
    String? url,
    String? title,
    MediaKind? kind,
    Value<int?> maxHeight = const Value.absent(),
    String? subtitles,
    Value<String?> uploader = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<String?> thumbnailUrl = const Value.absent(),
    TaskStatus? status,
    double? progress,
    Value<String?> error = const Value.absent(),
    Value<String?> path = const Value.absent(),
    Value<String?> playlistId = const Value.absent(),
    Value<String?> playlistTitle = const Value.absent(),
    Value<String?> referer = const Value.absent(),
    Value<String?> fileName = const Value.absent(),
    bool? direct,
  }) => TaskRow(
    id: id ?? this.id,
    url: url ?? this.url,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    maxHeight: maxHeight.present ? maxHeight.value : this.maxHeight,
    subtitles: subtitles ?? this.subtitles,
    uploader: uploader.present ? uploader.value : this.uploader,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    error: error.present ? error.value : this.error,
    path: path.present ? path.value : this.path,
    playlistId: playlistId.present ? playlistId.value : this.playlistId,
    playlistTitle: playlistTitle.present
        ? playlistTitle.value
        : this.playlistTitle,
    referer: referer.present ? referer.value : this.referer,
    fileName: fileName.present ? fileName.value : this.fileName,
    direct: direct ?? this.direct,
  );
  TaskRow copyWithCompanion(TasksCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      maxHeight: data.maxHeight.present ? data.maxHeight.value : this.maxHeight,
      subtitles: data.subtitles.present ? data.subtitles.value : this.subtitles,
      uploader: data.uploader.present ? data.uploader.value : this.uploader,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      error: data.error.present ? data.error.value : this.error,
      path: data.path.present ? data.path.value : this.path,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      playlistTitle: data.playlistTitle.present
          ? data.playlistTitle.value
          : this.playlistTitle,
      referer: data.referer.present ? data.referer.value : this.referer,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      direct: data.direct.present ? data.direct.value : this.direct,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('maxHeight: $maxHeight, ')
          ..write('subtitles: $subtitles, ')
          ..write('uploader: $uploader, ')
          ..write('durationMs: $durationMs, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('error: $error, ')
          ..write('path: $path, ')
          ..write('playlistId: $playlistId, ')
          ..write('playlistTitle: $playlistTitle, ')
          ..write('referer: $referer, ')
          ..write('fileName: $fileName, ')
          ..write('direct: $direct')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    url,
    title,
    kind,
    maxHeight,
    subtitles,
    uploader,
    durationMs,
    thumbnailUrl,
    status,
    progress,
    error,
    path,
    playlistId,
    playlistTitle,
    referer,
    fileName,
    direct,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.url == this.url &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.maxHeight == this.maxHeight &&
          other.subtitles == this.subtitles &&
          other.uploader == this.uploader &&
          other.durationMs == this.durationMs &&
          other.thumbnailUrl == this.thumbnailUrl &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.error == this.error &&
          other.path == this.path &&
          other.playlistId == this.playlistId &&
          other.playlistTitle == this.playlistTitle &&
          other.referer == this.referer &&
          other.fileName == this.fileName &&
          other.direct == this.direct);
}

class TasksCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> id;
  final Value<String> url;
  final Value<String> title;
  final Value<MediaKind> kind;
  final Value<int?> maxHeight;
  final Value<String> subtitles;
  final Value<String?> uploader;
  final Value<int?> durationMs;
  final Value<String?> thumbnailUrl;
  final Value<TaskStatus> status;
  final Value<double> progress;
  final Value<String?> error;
  final Value<String?> path;
  final Value<String?> playlistId;
  final Value<String?> playlistTitle;
  final Value<String?> referer;
  final Value<String?> fileName;
  final Value<bool> direct;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.maxHeight = const Value.absent(),
    this.subtitles = const Value.absent(),
    this.uploader = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.error = const Value.absent(),
    this.path = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.playlistTitle = const Value.absent(),
    this.referer = const Value.absent(),
    this.fileName = const Value.absent(),
    this.direct = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String url,
    required String title,
    required MediaKind kind,
    this.maxHeight = const Value.absent(),
    required String subtitles,
    this.uploader = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    required TaskStatus status,
    required double progress,
    this.error = const Value.absent(),
    this.path = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.playlistTitle = const Value.absent(),
    this.referer = const Value.absent(),
    this.fileName = const Value.absent(),
    this.direct = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       url = Value(url),
       title = Value(title),
       kind = Value(kind),
       subtitles = Value(subtitles),
       status = Value(status),
       progress = Value(progress);
  static Insertable<TaskRow> custom({
    Expression<String>? id,
    Expression<String>? url,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<int>? maxHeight,
    Expression<String>? subtitles,
    Expression<String>? uploader,
    Expression<int>? durationMs,
    Expression<String>? thumbnailUrl,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<String>? error,
    Expression<String>? path,
    Expression<String>? playlistId,
    Expression<String>? playlistTitle,
    Expression<String>? referer,
    Expression<String>? fileName,
    Expression<bool>? direct,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (maxHeight != null) 'max_height': maxHeight,
      if (subtitles != null) 'subtitles': subtitles,
      if (uploader != null) 'uploader': uploader,
      if (durationMs != null) 'duration_ms': durationMs,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (error != null) 'error': error,
      if (path != null) 'path': path,
      if (playlistId != null) 'playlist_id': playlistId,
      if (playlistTitle != null) 'playlist_title': playlistTitle,
      if (referer != null) 'referer': referer,
      if (fileName != null) 'file_name': fileName,
      if (direct != null) 'direct': direct,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? url,
    Value<String>? title,
    Value<MediaKind>? kind,
    Value<int?>? maxHeight,
    Value<String>? subtitles,
    Value<String?>? uploader,
    Value<int?>? durationMs,
    Value<String?>? thumbnailUrl,
    Value<TaskStatus>? status,
    Value<double>? progress,
    Value<String?>? error,
    Value<String?>? path,
    Value<String?>? playlistId,
    Value<String?>? playlistTitle,
    Value<String?>? referer,
    Value<String?>? fileName,
    Value<bool>? direct,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      maxHeight: maxHeight ?? this.maxHeight,
      subtitles: subtitles ?? this.subtitles,
      uploader: uploader ?? this.uploader,
      durationMs: durationMs ?? this.durationMs,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      error: error ?? this.error,
      path: path ?? this.path,
      playlistId: playlistId ?? this.playlistId,
      playlistTitle: playlistTitle ?? this.playlistTitle,
      referer: referer ?? this.referer,
      fileName: fileName ?? this.fileName,
      direct: direct ?? this.direct,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $TasksTable.$converterkind.toSql(kind.value),
      );
    }
    if (maxHeight.present) {
      map['max_height'] = Variable<int>(maxHeight.value);
    }
    if (subtitles.present) {
      map['subtitles'] = Variable<String>(subtitles.value);
    }
    if (uploader.present) {
      map['uploader'] = Variable<String>(uploader.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status.value),
      );
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (playlistTitle.present) {
      map['playlist_title'] = Variable<String>(playlistTitle.value);
    }
    if (referer.present) {
      map['referer'] = Variable<String>(referer.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (direct.present) {
      map['direct'] = Variable<bool>(direct.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('maxHeight: $maxHeight, ')
          ..write('subtitles: $subtitles, ')
          ..write('uploader: $uploader, ')
          ..write('durationMs: $durationMs, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('error: $error, ')
          ..write('path: $path, ')
          ..write('playlistId: $playlistId, ')
          ..write('playlistTitle: $playlistTitle, ')
          ..write('referer: $referer, ')
          ..write('fileName: $fileName, ')
          ..write('direct: $direct, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LibraryEntriesTable extends LibraryEntries
    with TableInfo<$LibraryEntriesTable, LibraryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MediaKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MediaKind>($LibraryEntriesTable.$converterkind);
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploaderMeta = const VerificationMeta(
    'uploader',
  );
  @override
  late final GeneratedColumn<String> uploader = GeneratedColumn<String>(
    'uploader',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolutionMeta = const VerificationMeta(
    'resolution',
  );
  @override
  late final GeneratedColumn<int> resolution = GeneratedColumn<int>(
    'resolution',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _renamedMeta = const VerificationMeta(
    'renamed',
  );
  @override
  late final GeneratedColumn<bool> renamed = GeneratedColumn<bool>(
    'renamed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("renamed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    kind,
    addedAt,
    uploader,
    durationMs,
    sizeBytes,
    path,
    thumbnailUrl,
    source,
    resolution,
    format,
    renamed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('uploader')) {
      context.handle(
        _uploaderMeta,
        uploader.isAcceptableOrUnknown(data['uploader']!, _uploaderMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('resolution')) {
      context.handle(
        _resolutionMeta,
        resolution.isAcceptableOrUnknown(data['resolution']!, _resolutionMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('renamed')) {
      context.handle(
        _renamedMeta,
        renamed.isAcceptableOrUnknown(data['renamed']!, _renamedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LibraryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: $LibraryEntriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      uploader: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uploader'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      ),
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      resolution: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resolution'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      ),
      renamed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}renamed'],
      )!,
    );
  }

  @override
  $LibraryEntriesTable createAlias(String alias) {
    return $LibraryEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MediaKind, String, String> $converterkind =
      const EnumNameConverter<MediaKind>(MediaKind.values);
}

class LibraryRow extends DataClass implements Insertable<LibraryRow> {
  final String id;
  final String title;
  final MediaKind kind;
  final DateTime addedAt;
  final String? uploader;
  final int? durationMs;
  final int? sizeBytes;
  final String? path;
  final String? thumbnailUrl;
  final String? source;
  final int? resolution;
  final String? format;

  /// The title was typed by the user and is shown as it is.
  final bool renamed;
  const LibraryRow({
    required this.id,
    required this.title,
    required this.kind,
    required this.addedAt,
    this.uploader,
    this.durationMs,
    this.sizeBytes,
    this.path,
    this.thumbnailUrl,
    this.source,
    this.resolution,
    this.format,
    required this.renamed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    {
      map['kind'] = Variable<String>(
        $LibraryEntriesTable.$converterkind.toSql(kind),
      );
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || uploader != null) {
      map['uploader'] = Variable<String>(uploader);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    if (!nullToAbsent || path != null) {
      map['path'] = Variable<String>(path);
    }
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || resolution != null) {
      map['resolution'] = Variable<int>(resolution);
    }
    if (!nullToAbsent || format != null) {
      map['format'] = Variable<String>(format);
    }
    map['renamed'] = Variable<bool>(renamed);
    return map;
  }

  LibraryEntriesCompanion toCompanion(bool nullToAbsent) {
    return LibraryEntriesCompanion(
      id: Value(id),
      title: Value(title),
      kind: Value(kind),
      addedAt: Value(addedAt),
      uploader: uploader == null && nullToAbsent
          ? const Value.absent()
          : Value(uploader),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      path: path == null && nullToAbsent ? const Value.absent() : Value(path),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailUrl),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      resolution: resolution == null && nullToAbsent
          ? const Value.absent()
          : Value(resolution),
      format: format == null && nullToAbsent
          ? const Value.absent()
          : Value(format),
      renamed: Value(renamed),
    );
  }

  factory LibraryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      kind: $LibraryEntriesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      uploader: serializer.fromJson<String?>(json['uploader']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      path: serializer.fromJson<String?>(json['path']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnailUrl']),
      source: serializer.fromJson<String?>(json['source']),
      resolution: serializer.fromJson<int?>(json['resolution']),
      format: serializer.fromJson<String?>(json['format']),
      renamed: serializer.fromJson<bool>(json['renamed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(
        $LibraryEntriesTable.$converterkind.toJson(kind),
      ),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'uploader': serializer.toJson<String?>(uploader),
      'durationMs': serializer.toJson<int?>(durationMs),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'path': serializer.toJson<String?>(path),
      'thumbnailUrl': serializer.toJson<String?>(thumbnailUrl),
      'source': serializer.toJson<String?>(source),
      'resolution': serializer.toJson<int?>(resolution),
      'format': serializer.toJson<String?>(format),
      'renamed': serializer.toJson<bool>(renamed),
    };
  }

  LibraryRow copyWith({
    String? id,
    String? title,
    MediaKind? kind,
    DateTime? addedAt,
    Value<String?> uploader = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> sizeBytes = const Value.absent(),
    Value<String?> path = const Value.absent(),
    Value<String?> thumbnailUrl = const Value.absent(),
    Value<String?> source = const Value.absent(),
    Value<int?> resolution = const Value.absent(),
    Value<String?> format = const Value.absent(),
    bool? renamed,
  }) => LibraryRow(
    id: id ?? this.id,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    addedAt: addedAt ?? this.addedAt,
    uploader: uploader.present ? uploader.value : this.uploader,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    path: path.present ? path.value : this.path,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
    source: source.present ? source.value : this.source,
    resolution: resolution.present ? resolution.value : this.resolution,
    format: format.present ? format.value : this.format,
    renamed: renamed ?? this.renamed,
  );
  LibraryRow copyWithCompanion(LibraryEntriesCompanion data) {
    return LibraryRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      uploader: data.uploader.present ? data.uploader.value : this.uploader,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      path: data.path.present ? data.path.value : this.path,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
      source: data.source.present ? data.source.value : this.source,
      resolution: data.resolution.present
          ? data.resolution.value
          : this.resolution,
      format: data.format.present ? data.format.value : this.format,
      renamed: data.renamed.present ? data.renamed.value : this.renamed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('addedAt: $addedAt, ')
          ..write('uploader: $uploader, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('path: $path, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('source: $source, ')
          ..write('resolution: $resolution, ')
          ..write('format: $format, ')
          ..write('renamed: $renamed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    kind,
    addedAt,
    uploader,
    durationMs,
    sizeBytes,
    path,
    thumbnailUrl,
    source,
    resolution,
    format,
    renamed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.addedAt == this.addedAt &&
          other.uploader == this.uploader &&
          other.durationMs == this.durationMs &&
          other.sizeBytes == this.sizeBytes &&
          other.path == this.path &&
          other.thumbnailUrl == this.thumbnailUrl &&
          other.source == this.source &&
          other.resolution == this.resolution &&
          other.format == this.format &&
          other.renamed == this.renamed);
}

class LibraryEntriesCompanion extends UpdateCompanion<LibraryRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<MediaKind> kind;
  final Value<DateTime> addedAt;
  final Value<String?> uploader;
  final Value<int?> durationMs;
  final Value<int?> sizeBytes;
  final Value<String?> path;
  final Value<String?> thumbnailUrl;
  final Value<String?> source;
  final Value<int?> resolution;
  final Value<String?> format;
  final Value<bool> renamed;
  final Value<int> rowid;
  const LibraryEntriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.uploader = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.path = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.source = const Value.absent(),
    this.resolution = const Value.absent(),
    this.format = const Value.absent(),
    this.renamed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryEntriesCompanion.insert({
    required String id,
    required String title,
    required MediaKind kind,
    required DateTime addedAt,
    this.uploader = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.path = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.source = const Value.absent(),
    this.resolution = const Value.absent(),
    this.format = const Value.absent(),
    this.renamed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       kind = Value(kind),
       addedAt = Value(addedAt);
  static Insertable<LibraryRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<DateTime>? addedAt,
    Expression<String>? uploader,
    Expression<int>? durationMs,
    Expression<int>? sizeBytes,
    Expression<String>? path,
    Expression<String>? thumbnailUrl,
    Expression<String>? source,
    Expression<int>? resolution,
    Expression<String>? format,
    Expression<bool>? renamed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (addedAt != null) 'added_at': addedAt,
      if (uploader != null) 'uploader': uploader,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (path != null) 'path': path,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (source != null) 'source': source,
      if (resolution != null) 'resolution': resolution,
      if (format != null) 'format': format,
      if (renamed != null) 'renamed': renamed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<MediaKind>? kind,
    Value<DateTime>? addedAt,
    Value<String?>? uploader,
    Value<int?>? durationMs,
    Value<int?>? sizeBytes,
    Value<String?>? path,
    Value<String?>? thumbnailUrl,
    Value<String?>? source,
    Value<int?>? resolution,
    Value<String?>? format,
    Value<bool>? renamed,
    Value<int>? rowid,
  }) {
    return LibraryEntriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      addedAt: addedAt ?? this.addedAt,
      uploader: uploader ?? this.uploader,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      path: path ?? this.path,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      source: source ?? this.source,
      resolution: resolution ?? this.resolution,
      format: format ?? this.format,
      renamed: renamed ?? this.renamed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $LibraryEntriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (uploader.present) {
      map['uploader'] = Variable<String>(uploader.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<int>(resolution.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (renamed.present) {
      map['renamed'] = Variable<bool>(renamed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('addedAt: $addedAt, ')
          ..write('uploader: $uploader, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('path: $path, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('source: $source, ')
          ..write('resolution: $resolution, ')
          ..write('format: $format, ')
          ..write('renamed: $renamed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $LibraryEntriesTable libraryEntries = $LibraryEntriesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tasks,
    libraryEntries,
    settings,
  ];
}

typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String url,
  required String title,
  required MediaKind kind,
  Value<int?> maxHeight,
  required String subtitles,
  Value<String?> uploader,
  Value<int?> durationMs,
  Value<String?> thumbnailUrl,
  required TaskStatus status,
  required double progress,
  Value<String?> error,
  Value<String?> path,
  Value<String?> playlistId,
  Value<String?> playlistTitle,
  Value<String?> referer,
  Value<String?> fileName,
  Value<bool> direct,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> url,
  Value<String> title,
  Value<MediaKind> kind,
  Value<int?> maxHeight,
  Value<String> subtitles,
  Value<String?> uploader,
  Value<int?> durationMs,
  Value<String?> thumbnailUrl,
  Value<TaskStatus> status,
  Value<double> progress,
  Value<String?> error,
  Value<String?> path,
  Value<String?> playlistId,
  Value<String?> playlistTitle,
  Value<String?> referer,
  Value<String?> fileName,
  Value<bool> direct,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MediaKind, MediaKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get maxHeight => $composableBuilder(
    column: $table.maxHeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitles => $composableBuilder(
    column: $table.subtitles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploader => $composableBuilder(
    column: $table.uploader,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TaskStatus, TaskStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playlistTitle => $composableBuilder(
    column: $table.playlistTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get direct => $composableBuilder(
    column: $table.direct,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxHeight => $composableBuilder(
    column: $table.maxHeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitles => $composableBuilder(
    column: $table.subtitles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploader => $composableBuilder(
    column: $table.uploader,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playlistTitle => $composableBuilder(
    column: $table.playlistTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get direct => $composableBuilder(
    column: $table.direct,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MediaKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get maxHeight =>
      $composableBuilder(column: $table.maxHeight, builder: (column) => column);

  GeneratedColumn<String> get subtitles =>
      $composableBuilder(column: $table.subtitles, builder: (column) => column);

  GeneratedColumn<String> get uploader =>
      $composableBuilder(column: $table.uploader, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TaskStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get playlistTitle => $composableBuilder(
    column: $table.playlistTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referer =>
      $composableBuilder(column: $table.referer, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<bool> get direct =>
      $composableBuilder(column: $table.direct, builder: (column) => column);
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          TaskRow,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (TaskRow, BaseReferences<_$AppDatabase, $TasksTable, TaskRow>),
          TaskRow,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<MediaKind> kind = const Value.absent(),
                Value<int?> maxHeight = const Value.absent(),
                Value<String> subtitles = const Value.absent(),
                Value<String?> uploader = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<TaskStatus> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<String?> playlistId = const Value.absent(),
                Value<String?> playlistTitle = const Value.absent(),
                Value<String?> referer = const Value.absent(),
                Value<String?> fileName = const Value.absent(),
                Value<bool> direct = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                url: url,
                title: title,
                kind: kind,
                maxHeight: maxHeight,
                subtitles: subtitles,
                uploader: uploader,
                durationMs: durationMs,
                thumbnailUrl: thumbnailUrl,
                status: status,
                progress: progress,
                error: error,
                path: path,
                playlistId: playlistId,
                playlistTitle: playlistTitle,
                referer: referer,
                fileName: fileName,
                direct: direct,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String url,
                required String title,
                required MediaKind kind,
                Value<int?> maxHeight = const Value.absent(),
                required String subtitles,
                Value<String?> uploader = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                required TaskStatus status,
                required double progress,
                Value<String?> error = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<String?> playlistId = const Value.absent(),
                Value<String?> playlistTitle = const Value.absent(),
                Value<String?> referer = const Value.absent(),
                Value<String?> fileName = const Value.absent(),
                Value<bool> direct = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                url: url,
                title: title,
                kind: kind,
                maxHeight: maxHeight,
                subtitles: subtitles,
                uploader: uploader,
                durationMs: durationMs,
                thumbnailUrl: thumbnailUrl,
                status: status,
                progress: progress,
                error: error,
                path: path,
                playlistId: playlistId,
                playlistTitle: playlistTitle,
                referer: referer,
                fileName: fileName,
                direct: direct,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, TaskRow>(table),
                  BaseReferences<_$AppDatabase, $TasksTable, TaskRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      TaskRow,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (TaskRow, BaseReferences<_$AppDatabase, $TasksTable, TaskRow>),
      TaskRow,
      PrefetchHooks Function()
    >;
typedef $$LibraryEntriesTableCreateCompanionBuilder =
    LibraryEntriesCompanion Function({
      required String id,
      required String title,
      required MediaKind kind,
      required DateTime addedAt,
      Value<String?> uploader,
      Value<int?> durationMs,
      Value<int?> sizeBytes,
      Value<String?> path,
      Value<String?> thumbnailUrl,
      Value<String?> source,
      Value<int?> resolution,
      Value<String?> format,
      Value<bool> renamed,
      Value<int> rowid,
    });
typedef $$LibraryEntriesTableUpdateCompanionBuilder =
    LibraryEntriesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<MediaKind> kind,
      Value<DateTime> addedAt,
      Value<String?> uploader,
      Value<int?> durationMs,
      Value<int?> sizeBytes,
      Value<String?> path,
      Value<String?> thumbnailUrl,
      Value<String?> source,
      Value<int?> resolution,
      Value<String?> format,
      Value<bool> renamed,
      Value<int> rowid,
    });

class $$LibraryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MediaKind, MediaKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploader => $composableBuilder(
    column: $table.uploader,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get renamed => $composableBuilder(
    column: $table.renamed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LibraryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploader => $composableBuilder(
    column: $table.uploader,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get renamed => $composableBuilder(
    column: $table.renamed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MediaKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<String> get uploader =>
      $composableBuilder(column: $table.uploader, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<bool> get renamed =>
      $composableBuilder(column: $table.renamed, builder: (column) => column);
}

class $$LibraryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryEntriesTable,
          LibraryRow,
          $$LibraryEntriesTableFilterComposer,
          $$LibraryEntriesTableOrderingComposer,
          $$LibraryEntriesTableAnnotationComposer,
          $$LibraryEntriesTableCreateCompanionBuilder,
          $$LibraryEntriesTableUpdateCompanionBuilder,
          (
            LibraryRow,
            BaseReferences<_$AppDatabase, $LibraryEntriesTable, LibraryRow>,
          ),
          LibraryRow,
          PrefetchHooks Function()
        > {
  $$LibraryEntriesTableTableManager(
    _$AppDatabase db,
    $LibraryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<MediaKind> kind = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<String?> uploader = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int?> resolution = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<bool> renamed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryEntriesCompanion(
                id: id,
                title: title,
                kind: kind,
                addedAt: addedAt,
                uploader: uploader,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                path: path,
                thumbnailUrl: thumbnailUrl,
                source: source,
                resolution: resolution,
                format: format,
                renamed: renamed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required MediaKind kind,
                required DateTime addedAt,
                Value<String?> uploader = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int?> resolution = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<bool> renamed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryEntriesCompanion.insert(
                id: id,
                title: title,
                kind: kind,
                addedAt: addedAt,
                uploader: uploader,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                path: path,
                thumbnailUrl: thumbnailUrl,
                source: source,
                resolution: resolution,
                format: format,
                renamed: renamed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryEntriesTable, LibraryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LibraryEntriesTable,
                    LibraryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LibraryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryEntriesTable,
      LibraryRow,
      $$LibraryEntriesTableFilterComposer,
      $$LibraryEntriesTableOrderingComposer,
      $$LibraryEntriesTableAnnotationComposer,
      $$LibraryEntriesTableCreateCompanionBuilder,
      $$LibraryEntriesTableUpdateCompanionBuilder,
      (
        LibraryRow,
        BaseReferences<_$AppDatabase, $LibraryEntriesTable, LibraryRow>,
      ),
      LibraryRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$LibraryEntriesTableTableManager get libraryEntries =>
      $$LibraryEntriesTableTableManager(_db, _db.libraryEntries);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
