// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ListeningSessionsTable extends ListeningSessions
    with TableInfo<$ListeningSessionsTable, ListeningSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListeningSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentMsMeta = const VerificationMeta(
    'currentMs',
  );
  @override
  late final GeneratedColumn<int> currentMs = GeneratedColumn<int>(
    'current_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listenedMsMeta = const VerificationMeta(
    'listenedMs',
  );
  @override
  late final GeneratedColumn<int> listenedMs = GeneratedColumn<int>(
    'listened_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<int> syncedAt = GeneratedColumn<int>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    bookId,
    startMs,
    currentMs,
    listenedMs,
    startedAt,
    updatedAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'listening_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListeningSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startMsMeta);
    }
    if (data.containsKey('current_ms')) {
      context.handle(
        _currentMsMeta,
        currentMs.isAcceptableOrUnknown(data['current_ms']!, _currentMsMeta),
      );
    } else if (isInserting) {
      context.missing(_currentMsMeta);
    }
    if (data.containsKey('listened_ms')) {
      context.handle(
        _listenedMsMeta,
        listenedMs.isAcceptableOrUnknown(data['listened_ms']!, _listenedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_listenedMsMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListeningSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListeningSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      currentMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_ms'],
      )!,
      listenedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listened_ms'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $ListeningSessionsTable createAlias(String alias) {
    return $ListeningSessionsTable(attachedDatabase, alias);
  }
}

class ListeningSession extends DataClass
    implements Insertable<ListeningSession> {
  final String id;

  /// ABS account that listened; another account never uploads it.
  final String userId;
  final String bookId;
  final int startMs;
  final int currentMs;
  final int listenedMs;
  final int startedAt;
  final int updatedAt;

  /// [updatedAt] of the version ABS has; behind it = still to sync.
  final int syncedAt;
  const ListeningSession({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.startMs,
    required this.currentMs,
    required this.listenedMs,
    required this.startedAt,
    required this.updatedAt,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['book_id'] = Variable<String>(bookId);
    map['start_ms'] = Variable<int>(startMs);
    map['current_ms'] = Variable<int>(currentMs);
    map['listened_ms'] = Variable<int>(listenedMs);
    map['started_at'] = Variable<int>(startedAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['synced_at'] = Variable<int>(syncedAt);
    return map;
  }

  ListeningSessionsCompanion toCompanion(bool nullToAbsent) {
    return ListeningSessionsCompanion(
      id: Value(id),
      userId: Value(userId),
      bookId: Value(bookId),
      startMs: Value(startMs),
      currentMs: Value(currentMs),
      listenedMs: Value(listenedMs),
      startedAt: Value(startedAt),
      updatedAt: Value(updatedAt),
      syncedAt: Value(syncedAt),
    );
  }

  factory ListeningSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListeningSession(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      bookId: serializer.fromJson<String>(json['bookId']),
      startMs: serializer.fromJson<int>(json['startMs']),
      currentMs: serializer.fromJson<int>(json['currentMs']),
      listenedMs: serializer.fromJson<int>(json['listenedMs']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      syncedAt: serializer.fromJson<int>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'bookId': serializer.toJson<String>(bookId),
      'startMs': serializer.toJson<int>(startMs),
      'currentMs': serializer.toJson<int>(currentMs),
      'listenedMs': serializer.toJson<int>(listenedMs),
      'startedAt': serializer.toJson<int>(startedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'syncedAt': serializer.toJson<int>(syncedAt),
    };
  }

  ListeningSession copyWith({
    String? id,
    String? userId,
    String? bookId,
    int? startMs,
    int? currentMs,
    int? listenedMs,
    int? startedAt,
    int? updatedAt,
    int? syncedAt,
  }) => ListeningSession(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    bookId: bookId ?? this.bookId,
    startMs: startMs ?? this.startMs,
    currentMs: currentMs ?? this.currentMs,
    listenedMs: listenedMs ?? this.listenedMs,
    startedAt: startedAt ?? this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  ListeningSession copyWithCompanion(ListeningSessionsCompanion data) {
    return ListeningSession(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      currentMs: data.currentMs.present ? data.currentMs.value : this.currentMs,
      listenedMs: data.listenedMs.present
          ? data.listenedMs.value
          : this.listenedMs,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListeningSession(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('bookId: $bookId, ')
          ..write('startMs: $startMs, ')
          ..write('currentMs: $currentMs, ')
          ..write('listenedMs: $listenedMs, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    bookId,
    startMs,
    currentMs,
    listenedMs,
    startedAt,
    updatedAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListeningSession &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.bookId == this.bookId &&
          other.startMs == this.startMs &&
          other.currentMs == this.currentMs &&
          other.listenedMs == this.listenedMs &&
          other.startedAt == this.startedAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt);
}

class ListeningSessionsCompanion extends UpdateCompanion<ListeningSession> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> bookId;
  final Value<int> startMs;
  final Value<int> currentMs;
  final Value<int> listenedMs;
  final Value<int> startedAt;
  final Value<int> updatedAt;
  final Value<int> syncedAt;
  final Value<int> rowid;
  const ListeningSessionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.startMs = const Value.absent(),
    this.currentMs = const Value.absent(),
    this.listenedMs = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListeningSessionsCompanion.insert({
    required String id,
    required String userId,
    required String bookId,
    required int startMs,
    required int currentMs,
    required int listenedMs,
    required int startedAt,
    required int updatedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       bookId = Value(bookId),
       startMs = Value(startMs),
       currentMs = Value(currentMs),
       listenedMs = Value(listenedMs),
       startedAt = Value(startedAt),
       updatedAt = Value(updatedAt);
  static Insertable<ListeningSession> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? bookId,
    Expression<int>? startMs,
    Expression<int>? currentMs,
    Expression<int>? listenedMs,
    Expression<int>? startedAt,
    Expression<int>? updatedAt,
    Expression<int>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (bookId != null) 'book_id': bookId,
      if (startMs != null) 'start_ms': startMs,
      if (currentMs != null) 'current_ms': currentMs,
      if (listenedMs != null) 'listened_ms': listenedMs,
      if (startedAt != null) 'started_at': startedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListeningSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? bookId,
    Value<int>? startMs,
    Value<int>? currentMs,
    Value<int>? listenedMs,
    Value<int>? startedAt,
    Value<int>? updatedAt,
    Value<int>? syncedAt,
    Value<int>? rowid,
  }) {
    return ListeningSessionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bookId: bookId ?? this.bookId,
      startMs: startMs ?? this.startMs,
      currentMs: currentMs ?? this.currentMs,
      listenedMs: listenedMs ?? this.listenedMs,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (currentMs.present) {
      map['current_ms'] = Variable<int>(currentMs.value);
    }
    if (listenedMs.present) {
      map['listened_ms'] = Variable<int>(listenedMs.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<int>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListeningSessionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('bookId: $bookId, ')
          ..write('startMs: $startMs, ')
          ..write('currentMs: $currentMs, ')
          ..write('listenedMs: $listenedMs, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressMarksTable extends ProgressMarks
    with TableInfo<$ProgressMarksTable, ProgressMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedMeta = const VerificationMeta(
    'finished',
  );
  @override
  late final GeneratedColumn<bool> finished = GeneratedColumn<bool>(
    'finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finished" IN (0, 1))',
    ),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    bookId,
    finished,
    durationMs,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressMark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('finished')) {
      context.handle(
        _finishedMeta,
        finished.isAcceptableOrUnknown(data['finished']!, _finishedMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, bookId};
  @override
  ProgressMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressMark(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      finished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finished'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProgressMarksTable createAlias(String alias) {
    return $ProgressMarksTable(attachedDatabase, alias);
  }
}

class ProgressMark extends DataClass implements Insertable<ProgressMark> {
  final String userId;
  final String bookId;
  final bool finished;
  final int durationMs;
  final int updatedAt;
  const ProgressMark({
    required this.userId,
    required this.bookId,
    required this.finished,
    required this.durationMs,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['book_id'] = Variable<String>(bookId);
    map['finished'] = Variable<bool>(finished);
    map['duration_ms'] = Variable<int>(durationMs);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ProgressMarksCompanion toCompanion(bool nullToAbsent) {
    return ProgressMarksCompanion(
      userId: Value(userId),
      bookId: Value(bookId),
      finished: Value(finished),
      durationMs: Value(durationMs),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProgressMark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressMark(
      userId: serializer.fromJson<String>(json['userId']),
      bookId: serializer.fromJson<String>(json['bookId']),
      finished: serializer.fromJson<bool>(json['finished']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'bookId': serializer.toJson<String>(bookId),
      'finished': serializer.toJson<bool>(finished),
      'durationMs': serializer.toJson<int>(durationMs),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ProgressMark copyWith({
    String? userId,
    String? bookId,
    bool? finished,
    int? durationMs,
    int? updatedAt,
  }) => ProgressMark(
    userId: userId ?? this.userId,
    bookId: bookId ?? this.bookId,
    finished: finished ?? this.finished,
    durationMs: durationMs ?? this.durationMs,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProgressMark copyWithCompanion(ProgressMarksCompanion data) {
    return ProgressMark(
      userId: data.userId.present ? data.userId.value : this.userId,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      finished: data.finished.present ? data.finished.value : this.finished,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressMark(')
          ..write('userId: $userId, ')
          ..write('bookId: $bookId, ')
          ..write('finished: $finished, ')
          ..write('durationMs: $durationMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, bookId, finished, durationMs, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressMark &&
          other.userId == this.userId &&
          other.bookId == this.bookId &&
          other.finished == this.finished &&
          other.durationMs == this.durationMs &&
          other.updatedAt == this.updatedAt);
}

class ProgressMarksCompanion extends UpdateCompanion<ProgressMark> {
  final Value<String> userId;
  final Value<String> bookId;
  final Value<bool> finished;
  final Value<int> durationMs;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ProgressMarksCompanion({
    this.userId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.finished = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressMarksCompanion.insert({
    required String userId,
    required String bookId,
    required bool finished,
    required int durationMs,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       bookId = Value(bookId),
       finished = Value(finished),
       durationMs = Value(durationMs),
       updatedAt = Value(updatedAt);
  static Insertable<ProgressMark> custom({
    Expression<String>? userId,
    Expression<String>? bookId,
    Expression<bool>? finished,
    Expression<int>? durationMs,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (bookId != null) 'book_id': bookId,
      if (finished != null) 'finished': finished,
      if (durationMs != null) 'duration_ms': durationMs,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressMarksCompanion copyWith({
    Value<String>? userId,
    Value<String>? bookId,
    Value<bool>? finished,
    Value<int>? durationMs,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProgressMarksCompanion(
      userId: userId ?? this.userId,
      bookId: bookId ?? this.bookId,
      finished: finished ?? this.finished,
      durationMs: durationMs ?? this.durationMs,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (finished.present) {
      map['finished'] = Variable<bool>(finished.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressMarksCompanion(')
          ..write('userId: $userId, ')
          ..write('bookId: $bookId, ')
          ..write('finished: $finished, ')
          ..write('durationMs: $durationMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookMediaTable extends BookMedia
    with TableInfo<$BookMediaTable, BookMediaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tracksJsonMeta = const VerificationMeta(
    'tracksJson',
  );
  @override
  late final GeneratedColumn<String> tracksJson = GeneratedColumn<String>(
    'tracks_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chaptersJsonMeta = const VerificationMeta(
    'chaptersJson',
  );
  @override
  late final GeneratedColumn<String> chaptersJson = GeneratedColumn<String>(
    'chapters_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadMeta = const VerificationMeta(
    'download',
  );
  @override
  late final GeneratedColumn<String> download = GeneratedColumn<String>(
    'download',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    tracksJson,
    chaptersJson,
    download,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookMediaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('tracks_json')) {
      context.handle(
        _tracksJsonMeta,
        tracksJson.isAcceptableOrUnknown(data['tracks_json']!, _tracksJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_tracksJsonMeta);
    }
    if (data.containsKey('chapters_json')) {
      context.handle(
        _chaptersJsonMeta,
        chaptersJson.isAcceptableOrUnknown(
          data['chapters_json']!,
          _chaptersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chaptersJsonMeta);
    }
    if (data.containsKey('download')) {
      context.handle(
        _downloadMeta,
        download.isAcceptableOrUnknown(data['download']!, _downloadMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  BookMediaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookMediaRow(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      tracksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracks_json'],
      )!,
      chaptersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapters_json'],
      )!,
      download: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BookMediaTable createAlias(String alias) {
    return $BookMediaTable(attachedDatabase, alias);
  }
}

class BookMediaRow extends DataClass implements Insertable<BookMediaRow> {
  final String bookId;
  final String tracksJson;
  final String chaptersJson;

  /// none|wanted|done — `wanted` survives a restart and resumes.
  final String download;
  final int updatedAt;
  const BookMediaRow({
    required this.bookId,
    required this.tracksJson,
    required this.chaptersJson,
    required this.download,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['tracks_json'] = Variable<String>(tracksJson);
    map['chapters_json'] = Variable<String>(chaptersJson);
    map['download'] = Variable<String>(download);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  BookMediaCompanion toCompanion(bool nullToAbsent) {
    return BookMediaCompanion(
      bookId: Value(bookId),
      tracksJson: Value(tracksJson),
      chaptersJson: Value(chaptersJson),
      download: Value(download),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookMediaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookMediaRow(
      bookId: serializer.fromJson<String>(json['bookId']),
      tracksJson: serializer.fromJson<String>(json['tracksJson']),
      chaptersJson: serializer.fromJson<String>(json['chaptersJson']),
      download: serializer.fromJson<String>(json['download']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<String>(bookId),
      'tracksJson': serializer.toJson<String>(tracksJson),
      'chaptersJson': serializer.toJson<String>(chaptersJson),
      'download': serializer.toJson<String>(download),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  BookMediaRow copyWith({
    String? bookId,
    String? tracksJson,
    String? chaptersJson,
    String? download,
    int? updatedAt,
  }) => BookMediaRow(
    bookId: bookId ?? this.bookId,
    tracksJson: tracksJson ?? this.tracksJson,
    chaptersJson: chaptersJson ?? this.chaptersJson,
    download: download ?? this.download,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookMediaRow copyWithCompanion(BookMediaCompanion data) {
    return BookMediaRow(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      tracksJson: data.tracksJson.present
          ? data.tracksJson.value
          : this.tracksJson,
      chaptersJson: data.chaptersJson.present
          ? data.chaptersJson.value
          : this.chaptersJson,
      download: data.download.present ? data.download.value : this.download,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookMediaRow(')
          ..write('bookId: $bookId, ')
          ..write('tracksJson: $tracksJson, ')
          ..write('chaptersJson: $chaptersJson, ')
          ..write('download: $download, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(bookId, tracksJson, chaptersJson, download, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookMediaRow &&
          other.bookId == this.bookId &&
          other.tracksJson == this.tracksJson &&
          other.chaptersJson == this.chaptersJson &&
          other.download == this.download &&
          other.updatedAt == this.updatedAt);
}

class BookMediaCompanion extends UpdateCompanion<BookMediaRow> {
  final Value<String> bookId;
  final Value<String> tracksJson;
  final Value<String> chaptersJson;
  final Value<String> download;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const BookMediaCompanion({
    this.bookId = const Value.absent(),
    this.tracksJson = const Value.absent(),
    this.chaptersJson = const Value.absent(),
    this.download = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookMediaCompanion.insert({
    required String bookId,
    required String tracksJson,
    required String chaptersJson,
    this.download = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       tracksJson = Value(tracksJson),
       chaptersJson = Value(chaptersJson),
       updatedAt = Value(updatedAt);
  static Insertable<BookMediaRow> custom({
    Expression<String>? bookId,
    Expression<String>? tracksJson,
    Expression<String>? chaptersJson,
    Expression<String>? download,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (tracksJson != null) 'tracks_json': tracksJson,
      if (chaptersJson != null) 'chapters_json': chaptersJson,
      if (download != null) 'download': download,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookMediaCompanion copyWith({
    Value<String>? bookId,
    Value<String>? tracksJson,
    Value<String>? chaptersJson,
    Value<String>? download,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return BookMediaCompanion(
      bookId: bookId ?? this.bookId,
      tracksJson: tracksJson ?? this.tracksJson,
      chaptersJson: chaptersJson ?? this.chaptersJson,
      download: download ?? this.download,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (tracksJson.present) {
      map['tracks_json'] = Variable<String>(tracksJson.value);
    }
    if (chaptersJson.present) {
      map['chapters_json'] = Variable<String>(chaptersJson.value);
    }
    if (download.present) {
      map['download'] = Variable<String>(download.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookMediaCompanion(')
          ..write('bookId: $bookId, ')
          ..write('tracksJson: $tracksJson, ')
          ..write('chaptersJson: $chaptersJson, ')
          ..write('download: $download, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompanionBooksTable extends CompanionBooks
    with TableInfo<$CompanionBooksTable, CompanionBook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompanionBooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _processorMeta = const VerificationMeta(
    'processor',
  );
  @override
  late final GeneratedColumn<String> processor = GeneratedColumn<String>(
    'processor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(kProcessorLocal),
  );
  static const VerificationMeta _serverEpochMeta = const VerificationMeta(
    'serverEpoch',
  );
  @override
  late final GeneratedColumn<String> serverEpoch = GeneratedColumn<String>(
    'server_epoch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverRevMeta = const VerificationMeta(
    'serverRev',
  );
  @override
  late final GeneratedColumn<int> serverRev = GeneratedColumn<int>(
    'server_rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    status,
    error,
    updatedAt,
    processor,
    serverEpoch,
    serverRev,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'companion_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompanionBook> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('processor')) {
      context.handle(
        _processorMeta,
        processor.isAcceptableOrUnknown(data['processor']!, _processorMeta),
      );
    }
    if (data.containsKey('server_epoch')) {
      context.handle(
        _serverEpochMeta,
        serverEpoch.isAcceptableOrUnknown(
          data['server_epoch']!,
          _serverEpochMeta,
        ),
      );
    }
    if (data.containsKey('server_rev')) {
      context.handle(
        _serverRevMeta,
        serverRev.isAcceptableOrUnknown(data['server_rev']!, _serverRevMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  CompanionBook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompanionBook(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      processor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processor'],
      )!,
      serverEpoch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_epoch'],
      ),
      serverRev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_rev'],
      )!,
    );
  }

  @override
  $CompanionBooksTable createAlias(String alias) {
    return $CompanionBooksTable(attachedDatabase, alias);
  }
}

class CompanionBook extends DataClass implements Insertable<CompanionBook> {
  final String bookId;
  final String status;
  final String? error;
  final int updatedAt;

  /// Who runs this book's jobs: `local` (this device's pipeline) or
  /// `server` (the Companion server — jobs/content here are a read-only
  /// mirror the local loop never touches).
  final String processor;

  /// Server sync cursor: the book's server epoch (changes on wipe) and the
  /// highest row rev already applied.
  final String? serverEpoch;
  final int serverRev;
  const CompanionBook({
    required this.bookId,
    required this.status,
    this.error,
    required this.updatedAt,
    required this.processor,
    this.serverEpoch,
    required this.serverRev,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    map['processor'] = Variable<String>(processor);
    if (!nullToAbsent || serverEpoch != null) {
      map['server_epoch'] = Variable<String>(serverEpoch);
    }
    map['server_rev'] = Variable<int>(serverRev);
    return map;
  }

  CompanionBooksCompanion toCompanion(bool nullToAbsent) {
    return CompanionBooksCompanion(
      bookId: Value(bookId),
      status: Value(status),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      updatedAt: Value(updatedAt),
      processor: Value(processor),
      serverEpoch: serverEpoch == null && nullToAbsent
          ? const Value.absent()
          : Value(serverEpoch),
      serverRev: Value(serverRev),
    );
  }

  factory CompanionBook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompanionBook(
      bookId: serializer.fromJson<String>(json['bookId']),
      status: serializer.fromJson<String>(json['status']),
      error: serializer.fromJson<String?>(json['error']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      processor: serializer.fromJson<String>(json['processor']),
      serverEpoch: serializer.fromJson<String?>(json['serverEpoch']),
      serverRev: serializer.fromJson<int>(json['serverRev']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<String>(bookId),
      'status': serializer.toJson<String>(status),
      'error': serializer.toJson<String?>(error),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'processor': serializer.toJson<String>(processor),
      'serverEpoch': serializer.toJson<String?>(serverEpoch),
      'serverRev': serializer.toJson<int>(serverRev),
    };
  }

  CompanionBook copyWith({
    String? bookId,
    String? status,
    Value<String?> error = const Value.absent(),
    int? updatedAt,
    String? processor,
    Value<String?> serverEpoch = const Value.absent(),
    int? serverRev,
  }) => CompanionBook(
    bookId: bookId ?? this.bookId,
    status: status ?? this.status,
    error: error.present ? error.value : this.error,
    updatedAt: updatedAt ?? this.updatedAt,
    processor: processor ?? this.processor,
    serverEpoch: serverEpoch.present ? serverEpoch.value : this.serverEpoch,
    serverRev: serverRev ?? this.serverRev,
  );
  CompanionBook copyWithCompanion(CompanionBooksCompanion data) {
    return CompanionBook(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      status: data.status.present ? data.status.value : this.status,
      error: data.error.present ? data.error.value : this.error,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      processor: data.processor.present ? data.processor.value : this.processor,
      serverEpoch: data.serverEpoch.present
          ? data.serverEpoch.value
          : this.serverEpoch,
      serverRev: data.serverRev.present ? data.serverRev.value : this.serverRev,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompanionBook(')
          ..write('bookId: $bookId, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('processor: $processor, ')
          ..write('serverEpoch: $serverEpoch, ')
          ..write('serverRev: $serverRev')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    status,
    error,
    updatedAt,
    processor,
    serverEpoch,
    serverRev,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompanionBook &&
          other.bookId == this.bookId &&
          other.status == this.status &&
          other.error == this.error &&
          other.updatedAt == this.updatedAt &&
          other.processor == this.processor &&
          other.serverEpoch == this.serverEpoch &&
          other.serverRev == this.serverRev);
}

class CompanionBooksCompanion extends UpdateCompanion<CompanionBook> {
  final Value<String> bookId;
  final Value<String> status;
  final Value<String?> error;
  final Value<int> updatedAt;
  final Value<String> processor;
  final Value<String?> serverEpoch;
  final Value<int> serverRev;
  final Value<int> rowid;
  const CompanionBooksCompanion({
    this.bookId = const Value.absent(),
    this.status = const Value.absent(),
    this.error = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.processor = const Value.absent(),
    this.serverEpoch = const Value.absent(),
    this.serverRev = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompanionBooksCompanion.insert({
    required String bookId,
    required String status,
    this.error = const Value.absent(),
    required int updatedAt,
    this.processor = const Value.absent(),
    this.serverEpoch = const Value.absent(),
    this.serverRev = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<CompanionBook> custom({
    Expression<String>? bookId,
    Expression<String>? status,
    Expression<String>? error,
    Expression<int>? updatedAt,
    Expression<String>? processor,
    Expression<String>? serverEpoch,
    Expression<int>? serverRev,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (status != null) 'status': status,
      if (error != null) 'error': error,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (processor != null) 'processor': processor,
      if (serverEpoch != null) 'server_epoch': serverEpoch,
      if (serverRev != null) 'server_rev': serverRev,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompanionBooksCompanion copyWith({
    Value<String>? bookId,
    Value<String>? status,
    Value<String?>? error,
    Value<int>? updatedAt,
    Value<String>? processor,
    Value<String?>? serverEpoch,
    Value<int>? serverRev,
    Value<int>? rowid,
  }) {
    return CompanionBooksCompanion(
      bookId: bookId ?? this.bookId,
      status: status ?? this.status,
      error: error ?? this.error,
      updatedAt: updatedAt ?? this.updatedAt,
      processor: processor ?? this.processor,
      serverEpoch: serverEpoch ?? this.serverEpoch,
      serverRev: serverRev ?? this.serverRev,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (processor.present) {
      map['processor'] = Variable<String>(processor.value);
    }
    if (serverEpoch.present) {
      map['server_epoch'] = Variable<String>(serverEpoch.value);
    }
    if (serverRev.present) {
      map['server_rev'] = Variable<int>(serverRev.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompanionBooksCompanion(')
          ..write('bookId: $bookId, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('processor: $processor, ')
          ..write('serverEpoch: $serverEpoch, ')
          ..write('serverRev: $serverRev, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookChaptersTable extends BookChapters
    with TableInfo<$BookChaptersTable, BookChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idxMeta = const VerificationMeta('idx');
  @override
  late final GeneratedColumn<int> idx = GeneratedColumn<int>(
    'idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioMeta = const VerificationMeta('audio');
  @override
  late final GeneratedColumn<String> audio = GeneratedColumn<String>(
    'audio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    idx,
    title,
    startMs,
    endMs,
    summary,
    audio,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookChapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('idx')) {
      context.handle(
        _idxMeta,
        idx.isAcceptableOrUnknown(data['idx']!, _idxMeta),
      );
    } else if (isInserting) {
      context.missing(_idxMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startMsMeta);
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endMsMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('audio')) {
      context.handle(
        _audioMeta,
        audio.isAcceptableOrUnknown(data['audio']!, _audioMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, idx};
  @override
  BookChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookChapter(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      idx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}idx'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      audio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio'],
      )!,
    );
  }

  @override
  $BookChaptersTable createAlias(String alias) {
    return $BookChaptersTable(attachedDatabase, alias);
  }
}

class BookChapter extends DataClass implements Insertable<BookChapter> {
  final String bookId;
  final int idx;
  final String title;
  final int startMs;
  final int endMs;
  final String summary;

  /// JSON list of the audio this chapter covers (`AudioPiece`); empty for
  /// chapters mirrored from the Companion server.
  final String audio;
  const BookChapter({
    required this.bookId,
    required this.idx,
    required this.title,
    required this.startMs,
    required this.endMs,
    required this.summary,
    required this.audio,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['idx'] = Variable<int>(idx);
    map['title'] = Variable<String>(title);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    map['summary'] = Variable<String>(summary);
    map['audio'] = Variable<String>(audio);
    return map;
  }

  BookChaptersCompanion toCompanion(bool nullToAbsent) {
    return BookChaptersCompanion(
      bookId: Value(bookId),
      idx: Value(idx),
      title: Value(title),
      startMs: Value(startMs),
      endMs: Value(endMs),
      summary: Value(summary),
      audio: Value(audio),
    );
  }

  factory BookChapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookChapter(
      bookId: serializer.fromJson<String>(json['bookId']),
      idx: serializer.fromJson<int>(json['idx']),
      title: serializer.fromJson<String>(json['title']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
      summary: serializer.fromJson<String>(json['summary']),
      audio: serializer.fromJson<String>(json['audio']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<String>(bookId),
      'idx': serializer.toJson<int>(idx),
      'title': serializer.toJson<String>(title),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
      'summary': serializer.toJson<String>(summary),
      'audio': serializer.toJson<String>(audio),
    };
  }

  BookChapter copyWith({
    String? bookId,
    int? idx,
    String? title,
    int? startMs,
    int? endMs,
    String? summary,
    String? audio,
  }) => BookChapter(
    bookId: bookId ?? this.bookId,
    idx: idx ?? this.idx,
    title: title ?? this.title,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
    summary: summary ?? this.summary,
    audio: audio ?? this.audio,
  );
  BookChapter copyWithCompanion(BookChaptersCompanion data) {
    return BookChapter(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      idx: data.idx.present ? data.idx.value : this.idx,
      title: data.title.present ? data.title.value : this.title,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
      summary: data.summary.present ? data.summary.value : this.summary,
      audio: data.audio.present ? data.audio.value : this.audio,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookChapter(')
          ..write('bookId: $bookId, ')
          ..write('idx: $idx, ')
          ..write('title: $title, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('summary: $summary, ')
          ..write('audio: $audio')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(bookId, idx, title, startMs, endMs, summary, audio);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookChapter &&
          other.bookId == this.bookId &&
          other.idx == this.idx &&
          other.title == this.title &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs &&
          other.summary == this.summary &&
          other.audio == this.audio);
}

class BookChaptersCompanion extends UpdateCompanion<BookChapter> {
  final Value<String> bookId;
  final Value<int> idx;
  final Value<String> title;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<String> summary;
  final Value<String> audio;
  final Value<int> rowid;
  const BookChaptersCompanion({
    this.bookId = const Value.absent(),
    this.idx = const Value.absent(),
    this.title = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.summary = const Value.absent(),
    this.audio = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookChaptersCompanion.insert({
    required String bookId,
    required int idx,
    required String title,
    required int startMs,
    required int endMs,
    this.summary = const Value.absent(),
    this.audio = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       idx = Value(idx),
       title = Value(title),
       startMs = Value(startMs),
       endMs = Value(endMs);
  static Insertable<BookChapter> custom({
    Expression<String>? bookId,
    Expression<int>? idx,
    Expression<String>? title,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<String>? summary,
    Expression<String>? audio,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (idx != null) 'idx': idx,
      if (title != null) 'title': title,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (summary != null) 'summary': summary,
      if (audio != null) 'audio': audio,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookChaptersCompanion copyWith({
    Value<String>? bookId,
    Value<int>? idx,
    Value<String>? title,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<String>? summary,
    Value<String>? audio,
    Value<int>? rowid,
  }) {
    return BookChaptersCompanion(
      bookId: bookId ?? this.bookId,
      idx: idx ?? this.idx,
      title: title ?? this.title,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      summary: summary ?? this.summary,
      audio: audio ?? this.audio,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (idx.present) {
      map['idx'] = Variable<int>(idx.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (audio.present) {
      map['audio'] = Variable<String>(audio.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookChaptersCompanion(')
          ..write('bookId: $bookId, ')
          ..write('idx: $idx, ')
          ..write('title: $title, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('summary: $summary, ')
          ..write('audio: $audio, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TranscriptSegmentsTable extends TranscriptSegments
    with TableInfo<$TranscriptSegmentsTable, TranscriptSegment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranscriptSegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdxMeta = const VerificationMeta(
    'chapterIdx',
  );
  @override
  late final GeneratedColumn<int> chapterIdx = GeneratedColumn<int>(
    'chapter_idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    chapterIdx,
    startMs,
    endMs,
    content,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transcript_segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranscriptSegment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter_idx')) {
      context.handle(
        _chapterIdxMeta,
        chapterIdx.isAcceptableOrUnknown(data['chapter_idx']!, _chapterIdxMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdxMeta);
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startMsMeta);
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endMsMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, chapterIdx, startMs},
  ];
  @override
  TranscriptSegment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranscriptSegment(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      chapterIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_idx'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $TranscriptSegmentsTable createAlias(String alias) {
    return $TranscriptSegmentsTable(attachedDatabase, alias);
  }
}

class TranscriptSegment extends DataClass
    implements Insertable<TranscriptSegment> {
  final String bookId;
  final int chapterIdx;
  final int startMs;
  final int endMs;
  final String content;
  const TranscriptSegment({
    required this.bookId,
    required this.chapterIdx,
    required this.startMs,
    required this.endMs,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['chapter_idx'] = Variable<int>(chapterIdx);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    map['content'] = Variable<String>(content);
    return map;
  }

  TranscriptSegmentsCompanion toCompanion(bool nullToAbsent) {
    return TranscriptSegmentsCompanion(
      bookId: Value(bookId),
      chapterIdx: Value(chapterIdx),
      startMs: Value(startMs),
      endMs: Value(endMs),
      content: Value(content),
    );
  }

  factory TranscriptSegment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranscriptSegment(
      bookId: serializer.fromJson<String>(json['bookId']),
      chapterIdx: serializer.fromJson<int>(json['chapterIdx']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<String>(bookId),
      'chapterIdx': serializer.toJson<int>(chapterIdx),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
      'content': serializer.toJson<String>(content),
    };
  }

  TranscriptSegment copyWith({
    String? bookId,
    int? chapterIdx,
    int? startMs,
    int? endMs,
    String? content,
  }) => TranscriptSegment(
    bookId: bookId ?? this.bookId,
    chapterIdx: chapterIdx ?? this.chapterIdx,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
    content: content ?? this.content,
  );
  TranscriptSegment copyWithCompanion(TranscriptSegmentsCompanion data) {
    return TranscriptSegment(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapterIdx: data.chapterIdx.present
          ? data.chapterIdx.value
          : this.chapterIdx,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranscriptSegment(')
          ..write('bookId: $bookId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, chapterIdx, startMs, endMs, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranscriptSegment &&
          other.bookId == this.bookId &&
          other.chapterIdx == this.chapterIdx &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs &&
          other.content == this.content);
}

class TranscriptSegmentsCompanion extends UpdateCompanion<TranscriptSegment> {
  final Value<String> bookId;
  final Value<int> chapterIdx;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<String> content;
  final Value<int> rowid;
  const TranscriptSegmentsCompanion({
    this.bookId = const Value.absent(),
    this.chapterIdx = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TranscriptSegmentsCompanion.insert({
    required String bookId,
    required int chapterIdx,
    required int startMs,
    required int endMs,
    required String content,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       chapterIdx = Value(chapterIdx),
       startMs = Value(startMs),
       endMs = Value(endMs),
       content = Value(content);
  static Insertable<TranscriptSegment> custom({
    Expression<String>? bookId,
    Expression<int>? chapterIdx,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (chapterIdx != null) 'chapter_idx': chapterIdx,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TranscriptSegmentsCompanion copyWith({
    Value<String>? bookId,
    Value<int>? chapterIdx,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return TranscriptSegmentsCompanion(
      bookId: bookId ?? this.bookId,
      chapterIdx: chapterIdx ?? this.chapterIdx,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (chapterIdx.present) {
      map['chapter_idx'] = Variable<int>(chapterIdx.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranscriptSegmentsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntityRowsTable extends EntityRows
    with TableInfo<$EntityRowsTable, EntityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _firstHeardMsMeta = const VerificationMeta(
    'firstHeardMs',
  );
  @override
  late final GeneratedColumn<int> firstHeardMs = GeneratedColumn<int>(
    'first_heard_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstChapterIdxMeta = const VerificationMeta(
    'firstChapterIdx',
  );
  @override
  late final GeneratedColumn<int> firstChapterIdx = GeneratedColumn<int>(
    'first_chapter_idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aliasesJsonMeta = const VerificationMeta(
    'aliasesJson',
  );
  @override
  late final GeneratedColumn<String> aliasesJson = GeneratedColumn<String>(
    'aliases_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _chapterIdxsJsonMeta = const VerificationMeta(
    'chapterIdxsJson',
  );
  @override
  late final GeneratedColumn<String> chapterIdxsJson = GeneratedColumn<String>(
    'chapter_idxs_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    kind,
    name,
    role,
    firstHeardMs,
    firstChapterIdx,
    aliasesJson,
    chapterIdxsJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('first_heard_ms')) {
      context.handle(
        _firstHeardMsMeta,
        firstHeardMs.isAcceptableOrUnknown(
          data['first_heard_ms']!,
          _firstHeardMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstHeardMsMeta);
    }
    if (data.containsKey('first_chapter_idx')) {
      context.handle(
        _firstChapterIdxMeta,
        firstChapterIdx.isAcceptableOrUnknown(
          data['first_chapter_idx']!,
          _firstChapterIdxMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstChapterIdxMeta);
    }
    if (data.containsKey('aliases_json')) {
      context.handle(
        _aliasesJsonMeta,
        aliasesJson.isAcceptableOrUnknown(
          data['aliases_json']!,
          _aliasesJsonMeta,
        ),
      );
    }
    if (data.containsKey('chapter_idxs_json')) {
      context.handle(
        _chapterIdxsJsonMeta,
        chapterIdxsJson.isAcceptableOrUnknown(
          data['chapter_idxs_json']!,
          _chapterIdxsJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      firstHeardMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_heard_ms'],
      )!,
      firstChapterIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_chapter_idx'],
      )!,
      aliasesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aliases_json'],
      )!,
      chapterIdxsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_idxs_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EntityRowsTable createAlias(String alias) {
    return $EntityRowsTable(attachedDatabase, alias);
  }
}

class EntityRow extends DataClass implements Insertable<EntityRow> {
  final String id;
  final String bookId;
  final String kind;
  final String name;
  final String role;
  final int firstHeardMs;
  final int firstChapterIdx;
  final String aliasesJson;
  final String chapterIdxsJson;
  final int updatedAt;
  const EntityRow({
    required this.id,
    required this.bookId,
    required this.kind,
    required this.name,
    required this.role,
    required this.firstHeardMs,
    required this.firstChapterIdx,
    required this.aliasesJson,
    required this.chapterIdxsJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    map['first_heard_ms'] = Variable<int>(firstHeardMs);
    map['first_chapter_idx'] = Variable<int>(firstChapterIdx);
    map['aliases_json'] = Variable<String>(aliasesJson);
    map['chapter_idxs_json'] = Variable<String>(chapterIdxsJson);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  EntityRowsCompanion toCompanion(bool nullToAbsent) {
    return EntityRowsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      kind: Value(kind),
      name: Value(name),
      role: Value(role),
      firstHeardMs: Value(firstHeardMs),
      firstChapterIdx: Value(firstChapterIdx),
      aliasesJson: Value(aliasesJson),
      chapterIdxsJson: Value(chapterIdxsJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory EntityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityRow(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      firstHeardMs: serializer.fromJson<int>(json['firstHeardMs']),
      firstChapterIdx: serializer.fromJson<int>(json['firstChapterIdx']),
      aliasesJson: serializer.fromJson<String>(json['aliasesJson']),
      chapterIdxsJson: serializer.fromJson<String>(json['chapterIdxsJson']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'firstHeardMs': serializer.toJson<int>(firstHeardMs),
      'firstChapterIdx': serializer.toJson<int>(firstChapterIdx),
      'aliasesJson': serializer.toJson<String>(aliasesJson),
      'chapterIdxsJson': serializer.toJson<String>(chapterIdxsJson),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  EntityRow copyWith({
    String? id,
    String? bookId,
    String? kind,
    String? name,
    String? role,
    int? firstHeardMs,
    int? firstChapterIdx,
    String? aliasesJson,
    String? chapterIdxsJson,
    int? updatedAt,
  }) => EntityRow(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    role: role ?? this.role,
    firstHeardMs: firstHeardMs ?? this.firstHeardMs,
    firstChapterIdx: firstChapterIdx ?? this.firstChapterIdx,
    aliasesJson: aliasesJson ?? this.aliasesJson,
    chapterIdxsJson: chapterIdxsJson ?? this.chapterIdxsJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EntityRow copyWithCompanion(EntityRowsCompanion data) {
    return EntityRow(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      firstHeardMs: data.firstHeardMs.present
          ? data.firstHeardMs.value
          : this.firstHeardMs,
      firstChapterIdx: data.firstChapterIdx.present
          ? data.firstChapterIdx.value
          : this.firstChapterIdx,
      aliasesJson: data.aliasesJson.present
          ? data.aliasesJson.value
          : this.aliasesJson,
      chapterIdxsJson: data.chapterIdxsJson.present
          ? data.chapterIdxsJson.value
          : this.chapterIdxsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityRow(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('firstHeardMs: $firstHeardMs, ')
          ..write('firstChapterIdx: $firstChapterIdx, ')
          ..write('aliasesJson: $aliasesJson, ')
          ..write('chapterIdxsJson: $chapterIdxsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    kind,
    name,
    role,
    firstHeardMs,
    firstChapterIdx,
    aliasesJson,
    chapterIdxsJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityRow &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.role == this.role &&
          other.firstHeardMs == this.firstHeardMs &&
          other.firstChapterIdx == this.firstChapterIdx &&
          other.aliasesJson == this.aliasesJson &&
          other.chapterIdxsJson == this.chapterIdxsJson &&
          other.updatedAt == this.updatedAt);
}

class EntityRowsCompanion extends UpdateCompanion<EntityRow> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String> kind;
  final Value<String> name;
  final Value<String> role;
  final Value<int> firstHeardMs;
  final Value<int> firstChapterIdx;
  final Value<String> aliasesJson;
  final Value<String> chapterIdxsJson;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const EntityRowsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.firstHeardMs = const Value.absent(),
    this.firstChapterIdx = const Value.absent(),
    this.aliasesJson = const Value.absent(),
    this.chapterIdxsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntityRowsCompanion.insert({
    required String id,
    required String bookId,
    required String kind,
    required String name,
    this.role = const Value.absent(),
    required int firstHeardMs,
    required int firstChapterIdx,
    this.aliasesJson = const Value.absent(),
    this.chapterIdxsJson = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       kind = Value(kind),
       name = Value(name),
       firstHeardMs = Value(firstHeardMs),
       firstChapterIdx = Value(firstChapterIdx),
       updatedAt = Value(updatedAt);
  static Insertable<EntityRow> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? role,
    Expression<int>? firstHeardMs,
    Expression<int>? firstChapterIdx,
    Expression<String>? aliasesJson,
    Expression<String>? chapterIdxsJson,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (firstHeardMs != null) 'first_heard_ms': firstHeardMs,
      if (firstChapterIdx != null) 'first_chapter_idx': firstChapterIdx,
      if (aliasesJson != null) 'aliases_json': aliasesJson,
      if (chapterIdxsJson != null) 'chapter_idxs_json': chapterIdxsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntityRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String>? kind,
    Value<String>? name,
    Value<String>? role,
    Value<int>? firstHeardMs,
    Value<int>? firstChapterIdx,
    Value<String>? aliasesJson,
    Value<String>? chapterIdxsJson,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return EntityRowsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      role: role ?? this.role,
      firstHeardMs: firstHeardMs ?? this.firstHeardMs,
      firstChapterIdx: firstChapterIdx ?? this.firstChapterIdx,
      aliasesJson: aliasesJson ?? this.aliasesJson,
      chapterIdxsJson: chapterIdxsJson ?? this.chapterIdxsJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (firstHeardMs.present) {
      map['first_heard_ms'] = Variable<int>(firstHeardMs.value);
    }
    if (firstChapterIdx.present) {
      map['first_chapter_idx'] = Variable<int>(firstChapterIdx.value);
    }
    if (aliasesJson.present) {
      map['aliases_json'] = Variable<String>(aliasesJson.value);
    }
    if (chapterIdxsJson.present) {
      map['chapter_idxs_json'] = Variable<String>(chapterIdxsJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityRowsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('firstHeardMs: $firstHeardMs, ')
          ..write('firstChapterIdx: $firstChapterIdx, ')
          ..write('aliasesJson: $aliasesJson, ')
          ..write('chapterIdxsJson: $chapterIdxsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntityVersionRowsTable extends EntityVersionRows
    with TableInfo<$EntityVersionRowsTable, EntityVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityVersionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _asOfChapterMeta = const VerificationMeta(
    'asOfChapter',
  );
  @override
  late final GeneratedColumn<int> asOfChapter = GeneratedColumn<int>(
    'as_of_chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptorMeta = const VerificationMeta(
    'descriptor',
  );
  @override
  late final GeneratedColumn<String> descriptor = GeneratedColumn<String>(
    'descriptor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    entityId,
    asOfChapter,
    descriptor,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_version_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntityVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('as_of_chapter')) {
      context.handle(
        _asOfChapterMeta,
        asOfChapter.isAcceptableOrUnknown(
          data['as_of_chapter']!,
          _asOfChapterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_asOfChapterMeta);
    }
    if (data.containsKey('descriptor')) {
      context.handle(
        _descriptorMeta,
        descriptor.isAcceptableOrUnknown(data['descriptor']!, _descriptorMeta),
      );
    } else if (isInserting) {
      context.missing(_descriptorMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityId, asOfChapter};
  @override
  EntityVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityVersionRow(
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      asOfChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}as_of_chapter'],
      )!,
      descriptor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descriptor'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
    );
  }

  @override
  $EntityVersionRowsTable createAlias(String alias) {
    return $EntityVersionRowsTable(attachedDatabase, alias);
  }
}

class EntityVersionRow extends DataClass
    implements Insertable<EntityVersionRow> {
  final String entityId;
  final int asOfChapter;
  final String descriptor;
  final String description;
  const EntityVersionRow({
    required this.entityId,
    required this.asOfChapter,
    required this.descriptor,
    required this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_id'] = Variable<String>(entityId);
    map['as_of_chapter'] = Variable<int>(asOfChapter);
    map['descriptor'] = Variable<String>(descriptor);
    map['description'] = Variable<String>(description);
    return map;
  }

  EntityVersionRowsCompanion toCompanion(bool nullToAbsent) {
    return EntityVersionRowsCompanion(
      entityId: Value(entityId),
      asOfChapter: Value(asOfChapter),
      descriptor: Value(descriptor),
      description: Value(description),
    );
  }

  factory EntityVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityVersionRow(
      entityId: serializer.fromJson<String>(json['entityId']),
      asOfChapter: serializer.fromJson<int>(json['asOfChapter']),
      descriptor: serializer.fromJson<String>(json['descriptor']),
      description: serializer.fromJson<String>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityId': serializer.toJson<String>(entityId),
      'asOfChapter': serializer.toJson<int>(asOfChapter),
      'descriptor': serializer.toJson<String>(descriptor),
      'description': serializer.toJson<String>(description),
    };
  }

  EntityVersionRow copyWith({
    String? entityId,
    int? asOfChapter,
    String? descriptor,
    String? description,
  }) => EntityVersionRow(
    entityId: entityId ?? this.entityId,
    asOfChapter: asOfChapter ?? this.asOfChapter,
    descriptor: descriptor ?? this.descriptor,
    description: description ?? this.description,
  );
  EntityVersionRow copyWithCompanion(EntityVersionRowsCompanion data) {
    return EntityVersionRow(
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      asOfChapter: data.asOfChapter.present
          ? data.asOfChapter.value
          : this.asOfChapter,
      descriptor: data.descriptor.present
          ? data.descriptor.value
          : this.descriptor,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityVersionRow(')
          ..write('entityId: $entityId, ')
          ..write('asOfChapter: $asOfChapter, ')
          ..write('descriptor: $descriptor, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(entityId, asOfChapter, descriptor, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityVersionRow &&
          other.entityId == this.entityId &&
          other.asOfChapter == this.asOfChapter &&
          other.descriptor == this.descriptor &&
          other.description == this.description);
}

class EntityVersionRowsCompanion extends UpdateCompanion<EntityVersionRow> {
  final Value<String> entityId;
  final Value<int> asOfChapter;
  final Value<String> descriptor;
  final Value<String> description;
  final Value<int> rowid;
  const EntityVersionRowsCompanion({
    this.entityId = const Value.absent(),
    this.asOfChapter = const Value.absent(),
    this.descriptor = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntityVersionRowsCompanion.insert({
    required String entityId,
    required int asOfChapter,
    required String descriptor,
    required String description,
    this.rowid = const Value.absent(),
  }) : entityId = Value(entityId),
       asOfChapter = Value(asOfChapter),
       descriptor = Value(descriptor),
       description = Value(description);
  static Insertable<EntityVersionRow> custom({
    Expression<String>? entityId,
    Expression<int>? asOfChapter,
    Expression<String>? descriptor,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityId != null) 'entity_id': entityId,
      if (asOfChapter != null) 'as_of_chapter': asOfChapter,
      if (descriptor != null) 'descriptor': descriptor,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntityVersionRowsCompanion copyWith({
    Value<String>? entityId,
    Value<int>? asOfChapter,
    Value<String>? descriptor,
    Value<String>? description,
    Value<int>? rowid,
  }) {
    return EntityVersionRowsCompanion(
      entityId: entityId ?? this.entityId,
      asOfChapter: asOfChapter ?? this.asOfChapter,
      descriptor: descriptor ?? this.descriptor,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (asOfChapter.present) {
      map['as_of_chapter'] = Variable<int>(asOfChapter.value);
    }
    if (descriptor.present) {
      map['descriptor'] = Variable<String>(descriptor.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityVersionRowsCompanion(')
          ..write('entityId: $entityId, ')
          ..write('asOfChapter: $asOfChapter, ')
          ..write('descriptor: $descriptor, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JobsTable extends Jobs with TableInfo<$JobsTable, Job> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdxMeta = const VerificationMeta(
    'chapterIdx',
  );
  @override
  late final GeneratedColumn<int> chapterIdx = GeneratedColumn<int>(
    'chapter_idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptMeta = const VerificationMeta(
    'attempt',
  );
  @override
  late final GeneratedColumn<int> attempt = GeneratedColumn<int>(
    'attempt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    chapterIdx,
    type,
    state,
    attempt,
    error,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Job> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter_idx')) {
      context.handle(
        _chapterIdxMeta,
        chapterIdx.isAcceptableOrUnknown(data['chapter_idx']!, _chapterIdxMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdxMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('attempt')) {
      context.handle(
        _attemptMeta,
        attempt.isAcceptableOrUnknown(data['attempt']!, _attemptMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, chapterIdx, type},
  ];
  @override
  Job map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Job(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      chapterIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_idx'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      attempt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $JobsTable createAlias(String alias) {
    return $JobsTable(attachedDatabase, alias);
  }
}

class Job extends DataClass implements Insertable<Job> {
  final String id;
  final String bookId;
  final int chapterIdx;
  final String type;
  final String state;
  final int attempt;
  final String? error;
  final int updatedAt;
  const Job({
    required this.id,
    required this.bookId,
    required this.chapterIdx,
    required this.type,
    required this.state,
    required this.attempt,
    this.error,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['chapter_idx'] = Variable<int>(chapterIdx);
    map['type'] = Variable<String>(type);
    map['state'] = Variable<String>(state);
    map['attempt'] = Variable<int>(attempt);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  JobsCompanion toCompanion(bool nullToAbsent) {
    return JobsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      chapterIdx: Value(chapterIdx),
      type: Value(type),
      state: Value(state),
      attempt: Value(attempt),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      updatedAt: Value(updatedAt),
    );
  }

  factory Job.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Job(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      chapterIdx: serializer.fromJson<int>(json['chapterIdx']),
      type: serializer.fromJson<String>(json['type']),
      state: serializer.fromJson<String>(json['state']),
      attempt: serializer.fromJson<int>(json['attempt']),
      error: serializer.fromJson<String?>(json['error']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'chapterIdx': serializer.toJson<int>(chapterIdx),
      'type': serializer.toJson<String>(type),
      'state': serializer.toJson<String>(state),
      'attempt': serializer.toJson<int>(attempt),
      'error': serializer.toJson<String?>(error),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Job copyWith({
    String? id,
    String? bookId,
    int? chapterIdx,
    String? type,
    String? state,
    int? attempt,
    Value<String?> error = const Value.absent(),
    int? updatedAt,
  }) => Job(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    chapterIdx: chapterIdx ?? this.chapterIdx,
    type: type ?? this.type,
    state: state ?? this.state,
    attempt: attempt ?? this.attempt,
    error: error.present ? error.value : this.error,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Job copyWithCompanion(JobsCompanion data) {
    return Job(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapterIdx: data.chapterIdx.present
          ? data.chapterIdx.value
          : this.chapterIdx,
      type: data.type.present ? data.type.value : this.type,
      state: data.state.present ? data.state.value : this.state,
      attempt: data.attempt.present ? data.attempt.value : this.attempt,
      error: data.error.present ? data.error.value : this.error,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Job(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('type: $type, ')
          ..write('state: $state, ')
          ..write('attempt: $attempt, ')
          ..write('error: $error, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    chapterIdx,
    type,
    state,
    attempt,
    error,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Job &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.chapterIdx == this.chapterIdx &&
          other.type == this.type &&
          other.state == this.state &&
          other.attempt == this.attempt &&
          other.error == this.error &&
          other.updatedAt == this.updatedAt);
}

class JobsCompanion extends UpdateCompanion<Job> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<int> chapterIdx;
  final Value<String> type;
  final Value<String> state;
  final Value<int> attempt;
  final Value<String?> error;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const JobsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.chapterIdx = const Value.absent(),
    this.type = const Value.absent(),
    this.state = const Value.absent(),
    this.attempt = const Value.absent(),
    this.error = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobsCompanion.insert({
    required String id,
    required String bookId,
    required int chapterIdx,
    required String type,
    required String state,
    this.attempt = const Value.absent(),
    this.error = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       chapterIdx = Value(chapterIdx),
       type = Value(type),
       state = Value(state),
       updatedAt = Value(updatedAt);
  static Insertable<Job> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<int>? chapterIdx,
    Expression<String>? type,
    Expression<String>? state,
    Expression<int>? attempt,
    Expression<String>? error,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (chapterIdx != null) 'chapter_idx': chapterIdx,
      if (type != null) 'type': type,
      if (state != null) 'state': state,
      if (attempt != null) 'attempt': attempt,
      if (error != null) 'error': error,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobsCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<int>? chapterIdx,
    Value<String>? type,
    Value<String>? state,
    Value<int>? attempt,
    Value<String?>? error,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return JobsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapterIdx: chapterIdx ?? this.chapterIdx,
      type: type ?? this.type,
      state: state ?? this.state,
      attempt: attempt ?? this.attempt,
      error: error ?? this.error,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (chapterIdx.present) {
      map['chapter_idx'] = Variable<int>(chapterIdx.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (attempt.present) {
      map['attempt'] = Variable<int>(attempt.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('type: $type, ')
          ..write('state: $state, ')
          ..write('attempt: $attempt, ')
          ..write('error: $error, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LibraryBooksTable extends LibraryBooks
    with TableInfo<$LibraryBooksTable, LibraryBook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryBooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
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
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seriesNameMeta = const VerificationMeta(
    'seriesName',
  );
  @override
  late final GeneratedColumn<String> seriesName = GeneratedColumn<String>(
    'series_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesNumMeta = const VerificationMeta(
    'seriesNum',
  );
  @override
  late final GeneratedColumn<int> seriesNum = GeneratedColumn<int>(
    'series_num',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverUpdatedAtMeta = const VerificationMeta(
    'coverUpdatedAt',
  );
  @override
  late final GeneratedColumn<int> coverUpdatedAt = GeneratedColumn<int>(
    'cover_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    title,
    author,
    durationMs,
    seriesName,
    seriesNum,
    coverUpdatedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryBook> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    } else if (isInserting) {
      context.missing(_authorMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('series_name')) {
      context.handle(
        _seriesNameMeta,
        seriesName.isAcceptableOrUnknown(data['series_name']!, _seriesNameMeta),
      );
    }
    if (data.containsKey('series_num')) {
      context.handle(
        _seriesNumMeta,
        seriesNum.isAcceptableOrUnknown(data['series_num']!, _seriesNumMeta),
      );
    }
    if (data.containsKey('cover_updated_at')) {
      context.handle(
        _coverUpdatedAtMeta,
        coverUpdatedAt.isAcceptableOrUnknown(
          data['cover_updated_at']!,
          _coverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  LibraryBook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryBook(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      seriesName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_name'],
      ),
      seriesNum: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}series_num'],
      ),
      coverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cover_updated_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LibraryBooksTable createAlias(String alias) {
    return $LibraryBooksTable(attachedDatabase, alias);
  }
}

class LibraryBook extends DataClass implements Insertable<LibraryBook> {
  final String bookId;
  final String title;
  final String author;
  final int durationMs;
  final String? seriesName;
  final int? seriesNum;
  final int? coverUpdatedAt;
  final int updatedAt;
  const LibraryBook({
    required this.bookId,
    required this.title,
    required this.author,
    required this.durationMs,
    this.seriesName,
    this.seriesNum,
    this.coverUpdatedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || seriesName != null) {
      map['series_name'] = Variable<String>(seriesName);
    }
    if (!nullToAbsent || seriesNum != null) {
      map['series_num'] = Variable<int>(seriesNum);
    }
    if (!nullToAbsent || coverUpdatedAt != null) {
      map['cover_updated_at'] = Variable<int>(coverUpdatedAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LibraryBooksCompanion toCompanion(bool nullToAbsent) {
    return LibraryBooksCompanion(
      bookId: Value(bookId),
      title: Value(title),
      author: Value(author),
      durationMs: Value(durationMs),
      seriesName: seriesName == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesName),
      seriesNum: seriesNum == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesNum),
      coverUpdatedAt: coverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUpdatedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LibraryBook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryBook(
      bookId: serializer.fromJson<String>(json['bookId']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      seriesName: serializer.fromJson<String?>(json['seriesName']),
      seriesNum: serializer.fromJson<int?>(json['seriesNum']),
      coverUpdatedAt: serializer.fromJson<int?>(json['coverUpdatedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<String>(bookId),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'durationMs': serializer.toJson<int>(durationMs),
      'seriesName': serializer.toJson<String?>(seriesName),
      'seriesNum': serializer.toJson<int?>(seriesNum),
      'coverUpdatedAt': serializer.toJson<int?>(coverUpdatedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LibraryBook copyWith({
    String? bookId,
    String? title,
    String? author,
    int? durationMs,
    Value<String?> seriesName = const Value.absent(),
    Value<int?> seriesNum = const Value.absent(),
    Value<int?> coverUpdatedAt = const Value.absent(),
    int? updatedAt,
  }) => LibraryBook(
    bookId: bookId ?? this.bookId,
    title: title ?? this.title,
    author: author ?? this.author,
    durationMs: durationMs ?? this.durationMs,
    seriesName: seriesName.present ? seriesName.value : this.seriesName,
    seriesNum: seriesNum.present ? seriesNum.value : this.seriesNum,
    coverUpdatedAt: coverUpdatedAt.present
        ? coverUpdatedAt.value
        : this.coverUpdatedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LibraryBook copyWithCompanion(LibraryBooksCompanion data) {
    return LibraryBook(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      seriesName: data.seriesName.present
          ? data.seriesName.value
          : this.seriesName,
      seriesNum: data.seriesNum.present ? data.seriesNum.value : this.seriesNum,
      coverUpdatedAt: data.coverUpdatedAt.present
          ? data.coverUpdatedAt.value
          : this.coverUpdatedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryBook(')
          ..write('bookId: $bookId, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('durationMs: $durationMs, ')
          ..write('seriesName: $seriesName, ')
          ..write('seriesNum: $seriesNum, ')
          ..write('coverUpdatedAt: $coverUpdatedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    title,
    author,
    durationMs,
    seriesName,
    seriesNum,
    coverUpdatedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryBook &&
          other.bookId == this.bookId &&
          other.title == this.title &&
          other.author == this.author &&
          other.durationMs == this.durationMs &&
          other.seriesName == this.seriesName &&
          other.seriesNum == this.seriesNum &&
          other.coverUpdatedAt == this.coverUpdatedAt &&
          other.updatedAt == this.updatedAt);
}

class LibraryBooksCompanion extends UpdateCompanion<LibraryBook> {
  final Value<String> bookId;
  final Value<String> title;
  final Value<String> author;
  final Value<int> durationMs;
  final Value<String?> seriesName;
  final Value<int?> seriesNum;
  final Value<int?> coverUpdatedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LibraryBooksCompanion({
    this.bookId = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.seriesName = const Value.absent(),
    this.seriesNum = const Value.absent(),
    this.coverUpdatedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryBooksCompanion.insert({
    required String bookId,
    required String title,
    required String author,
    required int durationMs,
    this.seriesName = const Value.absent(),
    this.seriesNum = const Value.absent(),
    this.coverUpdatedAt = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       title = Value(title),
       author = Value(author),
       durationMs = Value(durationMs),
       updatedAt = Value(updatedAt);
  static Insertable<LibraryBook> custom({
    Expression<String>? bookId,
    Expression<String>? title,
    Expression<String>? author,
    Expression<int>? durationMs,
    Expression<String>? seriesName,
    Expression<int>? seriesNum,
    Expression<int>? coverUpdatedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (durationMs != null) 'duration_ms': durationMs,
      if (seriesName != null) 'series_name': seriesName,
      if (seriesNum != null) 'series_num': seriesNum,
      if (coverUpdatedAt != null) 'cover_updated_at': coverUpdatedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryBooksCompanion copyWith({
    Value<String>? bookId,
    Value<String>? title,
    Value<String>? author,
    Value<int>? durationMs,
    Value<String?>? seriesName,
    Value<int?>? seriesNum,
    Value<int?>? coverUpdatedAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LibraryBooksCompanion(
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      durationMs: durationMs ?? this.durationMs,
      seriesName: seriesName ?? this.seriesName,
      seriesNum: seriesNum ?? this.seriesNum,
      coverUpdatedAt: coverUpdatedAt ?? this.coverUpdatedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (seriesName.present) {
      map['series_name'] = Variable<String>(seriesName.value);
    }
    if (seriesNum.present) {
      map['series_num'] = Variable<int>(seriesNum.value);
    }
    if (coverUpdatedAt.present) {
      map['cover_updated_at'] = Variable<int>(coverUpdatedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryBooksCompanion(')
          ..write('bookId: $bookId, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('durationMs: $durationMs, ')
          ..write('seriesName: $seriesName, ')
          ..write('seriesNum: $seriesNum, ')
          ..write('coverUpdatedAt: $coverUpdatedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImageAssetsTable extends ImageAssets
    with TableInfo<$ImageAssetsTable, ImageAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImageAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdxMeta = const VerificationMeta(
    'chapterIdx',
  );
  @override
  late final GeneratedColumn<int> chapterIdx = GeneratedColumn<int>(
    'chapter_idx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantIndexMeta = const VerificationMeta(
    'variantIndex',
  );
  @override
  late final GeneratedColumn<int> variantIndex = GeneratedColumn<int>(
    'variant_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    kind,
    targetId,
    chapterIdx,
    variantIndex,
    filePath,
    cacheKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'image_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImageAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('chapter_idx')) {
      context.handle(
        _chapterIdxMeta,
        chapterIdx.isAcceptableOrUnknown(data['chapter_idx']!, _chapterIdxMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdxMeta);
    }
    if (data.containsKey('variant_index')) {
      context.handle(
        _variantIndexMeta,
        variantIndex.isAcceptableOrUnknown(
          data['variant_index']!,
          _variantIndexMeta,
        ),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, kind, targetId, variantIndex},
  ];
  @override
  ImageAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImageAsset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      chapterIdx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_idx'],
      )!,
      variantIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}variant_index'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ImageAssetsTable createAlias(String alias) {
    return $ImageAssetsTable(attachedDatabase, alias);
  }
}

class ImageAsset extends DataClass implements Insertable<ImageAsset> {
  final String id;
  final String bookId;
  final String kind;

  /// Entity id for portraits/places, `ch<N>` for chapter art — never null so
  /// the unique key actually constrains (SQLite treats NULLs as distinct).
  final String targetId;

  /// Chapter this art belongs to (chapter art) or the chapter its subject is
  /// first heard in — drives the playhead-gated generation order.
  final int chapterIdx;
  final int variantIndex;
  final String filePath;

  /// Hash of (prompt, art style, reference-cover set, model, prompt version).
  /// A job whose key already has an asset is a no-op.
  final String cacheKey;
  final int createdAt;
  const ImageAsset({
    required this.id,
    required this.bookId,
    required this.kind,
    required this.targetId,
    required this.chapterIdx,
    required this.variantIndex,
    required this.filePath,
    required this.cacheKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['kind'] = Variable<String>(kind);
    map['target_id'] = Variable<String>(targetId);
    map['chapter_idx'] = Variable<int>(chapterIdx);
    map['variant_index'] = Variable<int>(variantIndex);
    map['file_path'] = Variable<String>(filePath);
    map['cache_key'] = Variable<String>(cacheKey);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ImageAssetsCompanion toCompanion(bool nullToAbsent) {
    return ImageAssetsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      kind: Value(kind),
      targetId: Value(targetId),
      chapterIdx: Value(chapterIdx),
      variantIndex: Value(variantIndex),
      filePath: Value(filePath),
      cacheKey: Value(cacheKey),
      createdAt: Value(createdAt),
    );
  }

  factory ImageAsset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImageAsset(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      kind: serializer.fromJson<String>(json['kind']),
      targetId: serializer.fromJson<String>(json['targetId']),
      chapterIdx: serializer.fromJson<int>(json['chapterIdx']),
      variantIndex: serializer.fromJson<int>(json['variantIndex']),
      filePath: serializer.fromJson<String>(json['filePath']),
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'kind': serializer.toJson<String>(kind),
      'targetId': serializer.toJson<String>(targetId),
      'chapterIdx': serializer.toJson<int>(chapterIdx),
      'variantIndex': serializer.toJson<int>(variantIndex),
      'filePath': serializer.toJson<String>(filePath),
      'cacheKey': serializer.toJson<String>(cacheKey),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ImageAsset copyWith({
    String? id,
    String? bookId,
    String? kind,
    String? targetId,
    int? chapterIdx,
    int? variantIndex,
    String? filePath,
    String? cacheKey,
    int? createdAt,
  }) => ImageAsset(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    kind: kind ?? this.kind,
    targetId: targetId ?? this.targetId,
    chapterIdx: chapterIdx ?? this.chapterIdx,
    variantIndex: variantIndex ?? this.variantIndex,
    filePath: filePath ?? this.filePath,
    cacheKey: cacheKey ?? this.cacheKey,
    createdAt: createdAt ?? this.createdAt,
  );
  ImageAsset copyWithCompanion(ImageAssetsCompanion data) {
    return ImageAsset(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      kind: data.kind.present ? data.kind.value : this.kind,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      chapterIdx: data.chapterIdx.present
          ? data.chapterIdx.value
          : this.chapterIdx,
      variantIndex: data.variantIndex.present
          ? data.variantIndex.value
          : this.variantIndex,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImageAsset(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('kind: $kind, ')
          ..write('targetId: $targetId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('variantIndex: $variantIndex, ')
          ..write('filePath: $filePath, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    kind,
    targetId,
    chapterIdx,
    variantIndex,
    filePath,
    cacheKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImageAsset &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.kind == this.kind &&
          other.targetId == this.targetId &&
          other.chapterIdx == this.chapterIdx &&
          other.variantIndex == this.variantIndex &&
          other.filePath == this.filePath &&
          other.cacheKey == this.cacheKey &&
          other.createdAt == this.createdAt);
}

class ImageAssetsCompanion extends UpdateCompanion<ImageAsset> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String> kind;
  final Value<String> targetId;
  final Value<int> chapterIdx;
  final Value<int> variantIndex;
  final Value<String> filePath;
  final Value<String> cacheKey;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ImageAssetsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.kind = const Value.absent(),
    this.targetId = const Value.absent(),
    this.chapterIdx = const Value.absent(),
    this.variantIndex = const Value.absent(),
    this.filePath = const Value.absent(),
    this.cacheKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImageAssetsCompanion.insert({
    required String id,
    required String bookId,
    required String kind,
    required String targetId,
    required int chapterIdx,
    this.variantIndex = const Value.absent(),
    required String filePath,
    required String cacheKey,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       kind = Value(kind),
       targetId = Value(targetId),
       chapterIdx = Value(chapterIdx),
       filePath = Value(filePath),
       cacheKey = Value(cacheKey),
       createdAt = Value(createdAt);
  static Insertable<ImageAsset> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? kind,
    Expression<String>? targetId,
    Expression<int>? chapterIdx,
    Expression<int>? variantIndex,
    Expression<String>? filePath,
    Expression<String>? cacheKey,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (kind != null) 'kind': kind,
      if (targetId != null) 'target_id': targetId,
      if (chapterIdx != null) 'chapter_idx': chapterIdx,
      if (variantIndex != null) 'variant_index': variantIndex,
      if (filePath != null) 'file_path': filePath,
      if (cacheKey != null) 'cache_key': cacheKey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImageAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String>? kind,
    Value<String>? targetId,
    Value<int>? chapterIdx,
    Value<int>? variantIndex,
    Value<String>? filePath,
    Value<String>? cacheKey,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ImageAssetsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      kind: kind ?? this.kind,
      targetId: targetId ?? this.targetId,
      chapterIdx: chapterIdx ?? this.chapterIdx,
      variantIndex: variantIndex ?? this.variantIndex,
      filePath: filePath ?? this.filePath,
      cacheKey: cacheKey ?? this.cacheKey,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (chapterIdx.present) {
      map['chapter_idx'] = Variable<int>(chapterIdx.value);
    }
    if (variantIndex.present) {
      map['variant_index'] = Variable<int>(variantIndex.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImageAssetsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('kind: $kind, ')
          ..write('targetId: $targetId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('variantIndex: $variantIndex, ')
          ..write('filePath: $filePath, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ListeningSessionsTable listeningSessions =
      $ListeningSessionsTable(this);
  late final $ProgressMarksTable progressMarks = $ProgressMarksTable(this);
  late final $BookMediaTable bookMedia = $BookMediaTable(this);
  late final $CompanionBooksTable companionBooks = $CompanionBooksTable(this);
  late final $BookChaptersTable bookChapters = $BookChaptersTable(this);
  late final $TranscriptSegmentsTable transcriptSegments =
      $TranscriptSegmentsTable(this);
  late final $EntityRowsTable entityRows = $EntityRowsTable(this);
  late final $EntityVersionRowsTable entityVersionRows =
      $EntityVersionRowsTable(this);
  late final $JobsTable jobs = $JobsTable(this);
  late final $LibraryBooksTable libraryBooks = $LibraryBooksTable(this);
  late final $ImageAssetsTable imageAssets = $ImageAssetsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    listeningSessions,
    progressMarks,
    bookMedia,
    companionBooks,
    bookChapters,
    transcriptSegments,
    entityRows,
    entityVersionRows,
    jobs,
    libraryBooks,
    imageAssets,
  ];
}

typedef $$ListeningSessionsTableCreateCompanionBuilder =
    ListeningSessionsCompanion Function({
      required String id,
      required String userId,
      required String bookId,
      required int startMs,
      required int currentMs,
      required int listenedMs,
      required int startedAt,
      required int updatedAt,
      Value<int> syncedAt,
      Value<int> rowid,
    });
typedef $$ListeningSessionsTableUpdateCompanionBuilder =
    ListeningSessionsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> bookId,
      Value<int> startMs,
      Value<int> currentMs,
      Value<int> listenedMs,
      Value<int> startedAt,
      Value<int> updatedAt,
      Value<int> syncedAt,
      Value<int> rowid,
    });

class $$ListeningSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ListeningSessionsTable> {
  $$ListeningSessionsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentMs => $composableBuilder(
    column: $table.currentMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listenedMs => $composableBuilder(
    column: $table.listenedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListeningSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ListeningSessionsTable> {
  $$ListeningSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentMs => $composableBuilder(
    column: $table.currentMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listenedMs => $composableBuilder(
    column: $table.listenedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListeningSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListeningSessionsTable> {
  $$ListeningSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get currentMs =>
      $composableBuilder(column: $table.currentMs, builder: (column) => column);

  GeneratedColumn<int> get listenedMs => $composableBuilder(
    column: $table.listenedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$ListeningSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListeningSessionsTable,
          ListeningSession,
          $$ListeningSessionsTableFilterComposer,
          $$ListeningSessionsTableOrderingComposer,
          $$ListeningSessionsTableAnnotationComposer,
          $$ListeningSessionsTableCreateCompanionBuilder,
          $$ListeningSessionsTableUpdateCompanionBuilder,
          (
            ListeningSession,
            BaseReferences<
              _$AppDatabase,
              $ListeningSessionsTable,
              ListeningSession
            >,
          ),
          ListeningSession,
          PrefetchHooks Function()
        > {
  $$ListeningSessionsTableTableManager(
    _$AppDatabase db,
    $ListeningSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListeningSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListeningSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListeningSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> currentMs = const Value.absent(),
                Value<int> listenedMs = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListeningSessionsCompanion(
                id: id,
                userId: userId,
                bookId: bookId,
                startMs: startMs,
                currentMs: currentMs,
                listenedMs: listenedMs,
                startedAt: startedAt,
                updatedAt: updatedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String bookId,
                required int startMs,
                required int currentMs,
                required int listenedMs,
                required int startedAt,
                required int updatedAt,
                Value<int> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListeningSessionsCompanion.insert(
                id: id,
                userId: userId,
                bookId: bookId,
                startMs: startMs,
                currentMs: currentMs,
                listenedMs: listenedMs,
                startedAt: startedAt,
                updatedAt: updatedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListeningSessionsTable, ListeningSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ListeningSessionsTable,
                    ListeningSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListeningSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListeningSessionsTable,
      ListeningSession,
      $$ListeningSessionsTableFilterComposer,
      $$ListeningSessionsTableOrderingComposer,
      $$ListeningSessionsTableAnnotationComposer,
      $$ListeningSessionsTableCreateCompanionBuilder,
      $$ListeningSessionsTableUpdateCompanionBuilder,
      (
        ListeningSession,
        BaseReferences<
          _$AppDatabase,
          $ListeningSessionsTable,
          ListeningSession
        >,
      ),
      ListeningSession,
      PrefetchHooks Function()
    >;
typedef $$ProgressMarksTableCreateCompanionBuilder =
    ProgressMarksCompanion Function({
      required String userId,
      required String bookId,
      required bool finished,
      required int durationMs,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ProgressMarksTableUpdateCompanionBuilder =
    ProgressMarksCompanion Function({
      Value<String> userId,
      Value<String> bookId,
      Value<bool> finished,
      Value<int> durationMs,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$ProgressMarksTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressMarksTable> {
  $$ProgressMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressMarksTable> {
  $$ProgressMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressMarksTable> {
  $$ProgressMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<bool> get finished =>
      $composableBuilder(column: $table.finished, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProgressMarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressMarksTable,
          ProgressMark,
          $$ProgressMarksTableFilterComposer,
          $$ProgressMarksTableOrderingComposer,
          $$ProgressMarksTableAnnotationComposer,
          $$ProgressMarksTableCreateCompanionBuilder,
          $$ProgressMarksTableUpdateCompanionBuilder,
          (
            ProgressMark,
            BaseReferences<_$AppDatabase, $ProgressMarksTable, ProgressMark>,
          ),
          ProgressMark,
          PrefetchHooks Function()
        > {
  $$ProgressMarksTableTableManager(_$AppDatabase db, $ProgressMarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressMarksCompanion(
                userId: userId,
                bookId: bookId,
                finished: finished,
                durationMs: durationMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String bookId,
                required bool finished,
                required int durationMs,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProgressMarksCompanion.insert(
                userId: userId,
                bookId: bookId,
                finished: finished,
                durationMs: durationMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressMarksTable, ProgressMark>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProgressMarksTable,
                    ProgressMark
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProgressMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressMarksTable,
      ProgressMark,
      $$ProgressMarksTableFilterComposer,
      $$ProgressMarksTableOrderingComposer,
      $$ProgressMarksTableAnnotationComposer,
      $$ProgressMarksTableCreateCompanionBuilder,
      $$ProgressMarksTableUpdateCompanionBuilder,
      (
        ProgressMark,
        BaseReferences<_$AppDatabase, $ProgressMarksTable, ProgressMark>,
      ),
      ProgressMark,
      PrefetchHooks Function()
    >;
typedef $$BookMediaTableCreateCompanionBuilder = BookMediaCompanion Function({
  required String bookId,
  required String tracksJson,
  required String chaptersJson,
  Value<String> download,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$BookMediaTableUpdateCompanionBuilder = BookMediaCompanion Function({
  Value<String> bookId,
  Value<String> tracksJson,
  Value<String> chaptersJson,
  Value<String> download,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$BookMediaTableFilterComposer
    extends Composer<_$AppDatabase, $BookMediaTable> {
  $$BookMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tracksJson => $composableBuilder(
    column: $table.tracksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chaptersJson => $composableBuilder(
    column: $table.chaptersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get download => $composableBuilder(
    column: $table.download,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $BookMediaTable> {
  $$BookMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tracksJson => $composableBuilder(
    column: $table.tracksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chaptersJson => $composableBuilder(
    column: $table.chaptersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get download => $composableBuilder(
    column: $table.download,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookMediaTable> {
  $$BookMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get tracksJson => $composableBuilder(
    column: $table.tracksJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chaptersJson => $composableBuilder(
    column: $table.chaptersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get download =>
      $composableBuilder(column: $table.download, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BookMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookMediaTable,
          BookMediaRow,
          $$BookMediaTableFilterComposer,
          $$BookMediaTableOrderingComposer,
          $$BookMediaTableAnnotationComposer,
          $$BookMediaTableCreateCompanionBuilder,
          $$BookMediaTableUpdateCompanionBuilder,
          (
            BookMediaRow,
            BaseReferences<_$AppDatabase, $BookMediaTable, BookMediaRow>,
          ),
          BookMediaRow,
          PrefetchHooks Function()
        > {
  $$BookMediaTableTableManager(_$AppDatabase db, $BookMediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> tracksJson = const Value.absent(),
                Value<String> chaptersJson = const Value.absent(),
                Value<String> download = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookMediaCompanion(
                bookId: bookId,
                tracksJson: tracksJson,
                chaptersJson: chaptersJson,
                download: download,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String tracksJson,
                required String chaptersJson,
                Value<String> download = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BookMediaCompanion.insert(
                bookId: bookId,
                tracksJson: tracksJson,
                chaptersJson: chaptersJson,
                download: download,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookMediaTable, BookMediaRow>(table),
                  BaseReferences<_$AppDatabase, $BookMediaTable, BookMediaRow>(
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

typedef $$BookMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookMediaTable,
      BookMediaRow,
      $$BookMediaTableFilterComposer,
      $$BookMediaTableOrderingComposer,
      $$BookMediaTableAnnotationComposer,
      $$BookMediaTableCreateCompanionBuilder,
      $$BookMediaTableUpdateCompanionBuilder,
      (
        BookMediaRow,
        BaseReferences<_$AppDatabase, $BookMediaTable, BookMediaRow>,
      ),
      BookMediaRow,
      PrefetchHooks Function()
    >;
typedef $$CompanionBooksTableCreateCompanionBuilder =
    CompanionBooksCompanion Function({
      required String bookId,
      required String status,
      Value<String?> error,
      required int updatedAt,
      Value<String> processor,
      Value<String?> serverEpoch,
      Value<int> serverRev,
      Value<int> rowid,
    });
typedef $$CompanionBooksTableUpdateCompanionBuilder =
    CompanionBooksCompanion Function({
      Value<String> bookId,
      Value<String> status,
      Value<String?> error,
      Value<int> updatedAt,
      Value<String> processor,
      Value<String?> serverEpoch,
      Value<int> serverRev,
      Value<int> rowid,
    });

class $$CompanionBooksTableFilterComposer
    extends Composer<_$AppDatabase, $CompanionBooksTable> {
  $$CompanionBooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processor => $composableBuilder(
    column: $table.processor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverEpoch => $composableBuilder(
    column: $table.serverEpoch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverRev => $composableBuilder(
    column: $table.serverRev,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompanionBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $CompanionBooksTable> {
  $$CompanionBooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processor => $composableBuilder(
    column: $table.processor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverEpoch => $composableBuilder(
    column: $table.serverEpoch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverRev => $composableBuilder(
    column: $table.serverRev,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompanionBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompanionBooksTable> {
  $$CompanionBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get processor =>
      $composableBuilder(column: $table.processor, builder: (column) => column);

  GeneratedColumn<String> get serverEpoch => $composableBuilder(
    column: $table.serverEpoch,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverRev =>
      $composableBuilder(column: $table.serverRev, builder: (column) => column);
}

class $$CompanionBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompanionBooksTable,
          CompanionBook,
          $$CompanionBooksTableFilterComposer,
          $$CompanionBooksTableOrderingComposer,
          $$CompanionBooksTableAnnotationComposer,
          $$CompanionBooksTableCreateCompanionBuilder,
          $$CompanionBooksTableUpdateCompanionBuilder,
          (
            CompanionBook,
            BaseReferences<_$AppDatabase, $CompanionBooksTable, CompanionBook>,
          ),
          CompanionBook,
          PrefetchHooks Function()
        > {
  $$CompanionBooksTableTableManager(
    _$AppDatabase db,
    $CompanionBooksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompanionBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompanionBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompanionBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> processor = const Value.absent(),
                Value<String?> serverEpoch = const Value.absent(),
                Value<int> serverRev = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompanionBooksCompanion(
                bookId: bookId,
                status: status,
                error: error,
                updatedAt: updatedAt,
                processor: processor,
                serverEpoch: serverEpoch,
                serverRev: serverRev,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String status,
                Value<String?> error = const Value.absent(),
                required int updatedAt,
                Value<String> processor = const Value.absent(),
                Value<String?> serverEpoch = const Value.absent(),
                Value<int> serverRev = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompanionBooksCompanion.insert(
                bookId: bookId,
                status: status,
                error: error,
                updatedAt: updatedAt,
                processor: processor,
                serverEpoch: serverEpoch,
                serverRev: serverRev,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompanionBooksTable, CompanionBook>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CompanionBooksTable,
                    CompanionBook
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompanionBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompanionBooksTable,
      CompanionBook,
      $$CompanionBooksTableFilterComposer,
      $$CompanionBooksTableOrderingComposer,
      $$CompanionBooksTableAnnotationComposer,
      $$CompanionBooksTableCreateCompanionBuilder,
      $$CompanionBooksTableUpdateCompanionBuilder,
      (
        CompanionBook,
        BaseReferences<_$AppDatabase, $CompanionBooksTable, CompanionBook>,
      ),
      CompanionBook,
      PrefetchHooks Function()
    >;
typedef $$BookChaptersTableCreateCompanionBuilder =
    BookChaptersCompanion Function({
      required String bookId,
      required int idx,
      required String title,
      required int startMs,
      required int endMs,
      Value<String> summary,
      Value<String> audio,
      Value<int> rowid,
    });
typedef $$BookChaptersTableUpdateCompanionBuilder =
    BookChaptersCompanion Function({
      Value<String> bookId,
      Value<int> idx,
      Value<String> title,
      Value<int> startMs,
      Value<int> endMs,
      Value<String> summary,
      Value<String> audio,
      Value<int> rowid,
    });

class $$BookChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $BookChaptersTable> {
  $$BookChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audio => $composableBuilder(
    column: $table.audio,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $BookChaptersTable> {
  $$BookChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get idx => $composableBuilder(
    column: $table.idx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audio => $composableBuilder(
    column: $table.audio,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookChaptersTable> {
  $$BookChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get idx =>
      $composableBuilder(column: $table.idx, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get audio =>
      $composableBuilder(column: $table.audio, builder: (column) => column);
}

class $$BookChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookChaptersTable,
          BookChapter,
          $$BookChaptersTableFilterComposer,
          $$BookChaptersTableOrderingComposer,
          $$BookChaptersTableAnnotationComposer,
          $$BookChaptersTableCreateCompanionBuilder,
          $$BookChaptersTableUpdateCompanionBuilder,
          (
            BookChapter,
            BaseReferences<_$AppDatabase, $BookChaptersTable, BookChapter>,
          ),
          BookChapter,
          PrefetchHooks Function()
        > {
  $$BookChaptersTableTableManager(_$AppDatabase db, $BookChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<int> idx = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> audio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookChaptersCompanion(
                bookId: bookId,
                idx: idx,
                title: title,
                startMs: startMs,
                endMs: endMs,
                summary: summary,
                audio: audio,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required int idx,
                required String title,
                required int startMs,
                required int endMs,
                Value<String> summary = const Value.absent(),
                Value<String> audio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookChaptersCompanion.insert(
                bookId: bookId,
                idx: idx,
                title: title,
                startMs: startMs,
                endMs: endMs,
                summary: summary,
                audio: audio,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookChaptersTable, BookChapter>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BookChaptersTable,
                    BookChapter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookChaptersTable,
      BookChapter,
      $$BookChaptersTableFilterComposer,
      $$BookChaptersTableOrderingComposer,
      $$BookChaptersTableAnnotationComposer,
      $$BookChaptersTableCreateCompanionBuilder,
      $$BookChaptersTableUpdateCompanionBuilder,
      (
        BookChapter,
        BaseReferences<_$AppDatabase, $BookChaptersTable, BookChapter>,
      ),
      BookChapter,
      PrefetchHooks Function()
    >;
typedef $$TranscriptSegmentsTableCreateCompanionBuilder =
    TranscriptSegmentsCompanion Function({
      required String bookId,
      required int chapterIdx,
      required int startMs,
      required int endMs,
      required String content,
      Value<int> rowid,
    });
typedef $$TranscriptSegmentsTableUpdateCompanionBuilder =
    TranscriptSegmentsCompanion Function({
      Value<String> bookId,
      Value<int> chapterIdx,
      Value<int> startMs,
      Value<int> endMs,
      Value<String> content,
      Value<int> rowid,
    });

class $$TranscriptSegmentsTableFilterComposer
    extends Composer<_$AppDatabase, $TranscriptSegmentsTable> {
  $$TranscriptSegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranscriptSegmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $TranscriptSegmentsTable> {
  $$TranscriptSegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranscriptSegmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranscriptSegmentsTable> {
  $$TranscriptSegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$TranscriptSegmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranscriptSegmentsTable,
          TranscriptSegment,
          $$TranscriptSegmentsTableFilterComposer,
          $$TranscriptSegmentsTableOrderingComposer,
          $$TranscriptSegmentsTableAnnotationComposer,
          $$TranscriptSegmentsTableCreateCompanionBuilder,
          $$TranscriptSegmentsTableUpdateCompanionBuilder,
          (
            TranscriptSegment,
            BaseReferences<
              _$AppDatabase,
              $TranscriptSegmentsTable,
              TranscriptSegment
            >,
          ),
          TranscriptSegment,
          PrefetchHooks Function()
        > {
  $$TranscriptSegmentsTableTableManager(
    _$AppDatabase db,
    $TranscriptSegmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranscriptSegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranscriptSegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranscriptSegmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<int> chapterIdx = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranscriptSegmentsCompanion(
                bookId: bookId,
                chapterIdx: chapterIdx,
                startMs: startMs,
                endMs: endMs,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required int chapterIdx,
                required int startMs,
                required int endMs,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => TranscriptSegmentsCompanion.insert(
                bookId: bookId,
                chapterIdx: chapterIdx,
                startMs: startMs,
                endMs: endMs,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TranscriptSegmentsTable, TranscriptSegment>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $TranscriptSegmentsTable,
                    TranscriptSegment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranscriptSegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranscriptSegmentsTable,
      TranscriptSegment,
      $$TranscriptSegmentsTableFilterComposer,
      $$TranscriptSegmentsTableOrderingComposer,
      $$TranscriptSegmentsTableAnnotationComposer,
      $$TranscriptSegmentsTableCreateCompanionBuilder,
      $$TranscriptSegmentsTableUpdateCompanionBuilder,
      (
        TranscriptSegment,
        BaseReferences<
          _$AppDatabase,
          $TranscriptSegmentsTable,
          TranscriptSegment
        >,
      ),
      TranscriptSegment,
      PrefetchHooks Function()
    >;
typedef $$EntityRowsTableCreateCompanionBuilder = EntityRowsCompanion Function({
  required String id,
  required String bookId,
  required String kind,
  required String name,
  Value<String> role,
  required int firstHeardMs,
  required int firstChapterIdx,
  Value<String> aliasesJson,
  Value<String> chapterIdxsJson,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$EntityRowsTableUpdateCompanionBuilder = EntityRowsCompanion Function({
  Value<String> id,
  Value<String> bookId,
  Value<String> kind,
  Value<String> name,
  Value<String> role,
  Value<int> firstHeardMs,
  Value<int> firstChapterIdx,
  Value<String> aliasesJson,
  Value<String> chapterIdxsJson,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$EntityRowsTableFilterComposer
    extends Composer<_$AppDatabase, $EntityRowsTable> {
  $$EntityRowsTableFilterComposer({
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

  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstHeardMs => $composableBuilder(
    column: $table.firstHeardMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstChapterIdx => $composableBuilder(
    column: $table.firstChapterIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aliasesJson => $composableBuilder(
    column: $table.aliasesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterIdxsJson => $composableBuilder(
    column: $table.chapterIdxsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntityRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityRowsTable> {
  $$EntityRowsTableOrderingComposer({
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

  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstHeardMs => $composableBuilder(
    column: $table.firstHeardMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstChapterIdx => $composableBuilder(
    column: $table.firstChapterIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliasesJson => $composableBuilder(
    column: $table.aliasesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterIdxsJson => $composableBuilder(
    column: $table.chapterIdxsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntityRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityRowsTable> {
  $$EntityRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get firstHeardMs => $composableBuilder(
    column: $table.firstHeardMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstChapterIdx => $composableBuilder(
    column: $table.firstChapterIdx,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aliasesJson => $composableBuilder(
    column: $table.aliasesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterIdxsJson => $composableBuilder(
    column: $table.chapterIdxsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EntityRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntityRowsTable,
          EntityRow,
          $$EntityRowsTableFilterComposer,
          $$EntityRowsTableOrderingComposer,
          $$EntityRowsTableAnnotationComposer,
          $$EntityRowsTableCreateCompanionBuilder,
          $$EntityRowsTableUpdateCompanionBuilder,
          (
            EntityRow,
            BaseReferences<_$AppDatabase, $EntityRowsTable, EntityRow>,
          ),
          EntityRow,
          PrefetchHooks Function()
        > {
  $$EntityRowsTableTableManager(_$AppDatabase db, $EntityRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> firstHeardMs = const Value.absent(),
                Value<int> firstChapterIdx = const Value.absent(),
                Value<String> aliasesJson = const Value.absent(),
                Value<String> chapterIdxsJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityRowsCompanion(
                id: id,
                bookId: bookId,
                kind: kind,
                name: name,
                role: role,
                firstHeardMs: firstHeardMs,
                firstChapterIdx: firstChapterIdx,
                aliasesJson: aliasesJson,
                chapterIdxsJson: chapterIdxsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                required String kind,
                required String name,
                Value<String> role = const Value.absent(),
                required int firstHeardMs,
                required int firstChapterIdx,
                Value<String> aliasesJson = const Value.absent(),
                Value<String> chapterIdxsJson = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EntityRowsCompanion.insert(
                id: id,
                bookId: bookId,
                kind: kind,
                name: name,
                role: role,
                firstHeardMs: firstHeardMs,
                firstChapterIdx: firstChapterIdx,
                aliasesJson: aliasesJson,
                chapterIdxsJson: chapterIdxsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntityRowsTable, EntityRow>(table),
                  BaseReferences<_$AppDatabase, $EntityRowsTable, EntityRow>(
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

typedef $$EntityRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntityRowsTable,
      EntityRow,
      $$EntityRowsTableFilterComposer,
      $$EntityRowsTableOrderingComposer,
      $$EntityRowsTableAnnotationComposer,
      $$EntityRowsTableCreateCompanionBuilder,
      $$EntityRowsTableUpdateCompanionBuilder,
      (EntityRow, BaseReferences<_$AppDatabase, $EntityRowsTable, EntityRow>),
      EntityRow,
      PrefetchHooks Function()
    >;
typedef $$EntityVersionRowsTableCreateCompanionBuilder =
    EntityVersionRowsCompanion Function({
      required String entityId,
      required int asOfChapter,
      required String descriptor,
      required String description,
      Value<int> rowid,
    });
typedef $$EntityVersionRowsTableUpdateCompanionBuilder =
    EntityVersionRowsCompanion Function({
      Value<String> entityId,
      Value<int> asOfChapter,
      Value<String> descriptor,
      Value<String> description,
      Value<int> rowid,
    });

class $$EntityVersionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $EntityVersionRowsTable> {
  $$EntityVersionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get asOfChapter => $composableBuilder(
    column: $table.asOfChapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptor => $composableBuilder(
    column: $table.descriptor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntityVersionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityVersionRowsTable> {
  $$EntityVersionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get asOfChapter => $composableBuilder(
    column: $table.asOfChapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptor => $composableBuilder(
    column: $table.descriptor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntityVersionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityVersionRowsTable> {
  $$EntityVersionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get asOfChapter => $composableBuilder(
    column: $table.asOfChapter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get descriptor => $composableBuilder(
    column: $table.descriptor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );
}

class $$EntityVersionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntityVersionRowsTable,
          EntityVersionRow,
          $$EntityVersionRowsTableFilterComposer,
          $$EntityVersionRowsTableOrderingComposer,
          $$EntityVersionRowsTableAnnotationComposer,
          $$EntityVersionRowsTableCreateCompanionBuilder,
          $$EntityVersionRowsTableUpdateCompanionBuilder,
          (
            EntityVersionRow,
            BaseReferences<
              _$AppDatabase,
              $EntityVersionRowsTable,
              EntityVersionRow
            >,
          ),
          EntityVersionRow,
          PrefetchHooks Function()
        > {
  $$EntityVersionRowsTableTableManager(
    _$AppDatabase db,
    $EntityVersionRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityVersionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityVersionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityVersionRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> entityId = const Value.absent(),
                Value<int> asOfChapter = const Value.absent(),
                Value<String> descriptor = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityVersionRowsCompanion(
                entityId: entityId,
                asOfChapter: asOfChapter,
                descriptor: descriptor,
                description: description,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entityId,
                required int asOfChapter,
                required String descriptor,
                required String description,
                Value<int> rowid = const Value.absent(),
              }) => EntityVersionRowsCompanion.insert(
                entityId: entityId,
                asOfChapter: asOfChapter,
                descriptor: descriptor,
                description: description,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntityVersionRowsTable, EntityVersionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EntityVersionRowsTable,
                    EntityVersionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntityVersionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntityVersionRowsTable,
      EntityVersionRow,
      $$EntityVersionRowsTableFilterComposer,
      $$EntityVersionRowsTableOrderingComposer,
      $$EntityVersionRowsTableAnnotationComposer,
      $$EntityVersionRowsTableCreateCompanionBuilder,
      $$EntityVersionRowsTableUpdateCompanionBuilder,
      (
        EntityVersionRow,
        BaseReferences<
          _$AppDatabase,
          $EntityVersionRowsTable,
          EntityVersionRow
        >,
      ),
      EntityVersionRow,
      PrefetchHooks Function()
    >;
typedef $$JobsTableCreateCompanionBuilder = JobsCompanion Function({
  required String id,
  required String bookId,
  required int chapterIdx,
  required String type,
  required String state,
  Value<int> attempt,
  Value<String?> error,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$JobsTableUpdateCompanionBuilder = JobsCompanion Function({
  Value<String> id,
  Value<String> bookId,
  Value<int> chapterIdx,
  Value<String> type,
  Value<String> state,
  Value<int> attempt,
  Value<String?> error,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$JobsTableFilterComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableFilterComposer({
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

  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JobsTableOrderingComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableOrderingComposer({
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

  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempt =>
      $composableBuilder(column: $table.attempt, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$JobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobsTable,
          Job,
          $$JobsTableFilterComposer,
          $$JobsTableOrderingComposer,
          $$JobsTableAnnotationComposer,
          $$JobsTableCreateCompanionBuilder,
          $$JobsTableUpdateCompanionBuilder,
          (Job, BaseReferences<_$AppDatabase, $JobsTable, Job>),
          Job,
          PrefetchHooks Function()
        > {
  $$JobsTableTableManager(_$AppDatabase db, $JobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<int> chapterIdx = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> attempt = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobsCompanion(
                id: id,
                bookId: bookId,
                chapterIdx: chapterIdx,
                type: type,
                state: state,
                attempt: attempt,
                error: error,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                required int chapterIdx,
                required String type,
                required String state,
                Value<int> attempt = const Value.absent(),
                Value<String?> error = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => JobsCompanion.insert(
                id: id,
                bookId: bookId,
                chapterIdx: chapterIdx,
                type: type,
                state: state,
                attempt: attempt,
                error: error,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JobsTable, Job>(table),
                  BaseReferences<_$AppDatabase, $JobsTable, Job>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobsTable,
      Job,
      $$JobsTableFilterComposer,
      $$JobsTableOrderingComposer,
      $$JobsTableAnnotationComposer,
      $$JobsTableCreateCompanionBuilder,
      $$JobsTableUpdateCompanionBuilder,
      (Job, BaseReferences<_$AppDatabase, $JobsTable, Job>),
      Job,
      PrefetchHooks Function()
    >;
typedef $$LibraryBooksTableCreateCompanionBuilder =
    LibraryBooksCompanion Function({
      required String bookId,
      required String title,
      required String author,
      required int durationMs,
      Value<String?> seriesName,
      Value<int?> seriesNum,
      Value<int?> coverUpdatedAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LibraryBooksTableUpdateCompanionBuilder =
    LibraryBooksCompanion Function({
      Value<String> bookId,
      Value<String> title,
      Value<String> author,
      Value<int> durationMs,
      Value<String?> seriesName,
      Value<int?> seriesNum,
      Value<int?> coverUpdatedAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LibraryBooksTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryBooksTable> {
  $$LibraryBooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seriesName => $composableBuilder(
    column: $table.seriesName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seriesNum => $composableBuilder(
    column: $table.seriesNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coverUpdatedAt => $composableBuilder(
    column: $table.coverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LibraryBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryBooksTable> {
  $$LibraryBooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriesName => $composableBuilder(
    column: $table.seriesName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seriesNum => $composableBuilder(
    column: $table.seriesNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coverUpdatedAt => $composableBuilder(
    column: $table.coverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryBooksTable> {
  $$LibraryBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seriesName => $composableBuilder(
    column: $table.seriesName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seriesNum =>
      $composableBuilder(column: $table.seriesNum, builder: (column) => column);

  GeneratedColumn<int> get coverUpdatedAt => $composableBuilder(
    column: $table.coverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LibraryBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryBooksTable,
          LibraryBook,
          $$LibraryBooksTableFilterComposer,
          $$LibraryBooksTableOrderingComposer,
          $$LibraryBooksTableAnnotationComposer,
          $$LibraryBooksTableCreateCompanionBuilder,
          $$LibraryBooksTableUpdateCompanionBuilder,
          (
            LibraryBook,
            BaseReferences<_$AppDatabase, $LibraryBooksTable, LibraryBook>,
          ),
          LibraryBook,
          PrefetchHooks Function()
        > {
  $$LibraryBooksTableTableManager(_$AppDatabase db, $LibraryBooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String?> seriesName = const Value.absent(),
                Value<int?> seriesNum = const Value.absent(),
                Value<int?> coverUpdatedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryBooksCompanion(
                bookId: bookId,
                title: title,
                author: author,
                durationMs: durationMs,
                seriesName: seriesName,
                seriesNum: seriesNum,
                coverUpdatedAt: coverUpdatedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String title,
                required String author,
                required int durationMs,
                Value<String?> seriesName = const Value.absent(),
                Value<int?> seriesNum = const Value.absent(),
                Value<int?> coverUpdatedAt = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LibraryBooksCompanion.insert(
                bookId: bookId,
                title: title,
                author: author,
                durationMs: durationMs,
                seriesName: seriesName,
                seriesNum: seriesNum,
                coverUpdatedAt: coverUpdatedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryBooksTable, LibraryBook>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LibraryBooksTable,
                    LibraryBook
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LibraryBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryBooksTable,
      LibraryBook,
      $$LibraryBooksTableFilterComposer,
      $$LibraryBooksTableOrderingComposer,
      $$LibraryBooksTableAnnotationComposer,
      $$LibraryBooksTableCreateCompanionBuilder,
      $$LibraryBooksTableUpdateCompanionBuilder,
      (
        LibraryBook,
        BaseReferences<_$AppDatabase, $LibraryBooksTable, LibraryBook>,
      ),
      LibraryBook,
      PrefetchHooks Function()
    >;
typedef $$ImageAssetsTableCreateCompanionBuilder =
    ImageAssetsCompanion Function({
      required String id,
      required String bookId,
      required String kind,
      required String targetId,
      required int chapterIdx,
      Value<int> variantIndex,
      required String filePath,
      required String cacheKey,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ImageAssetsTableUpdateCompanionBuilder =
    ImageAssetsCompanion Function({
      Value<String> id,
      Value<String> bookId,
      Value<String> kind,
      Value<String> targetId,
      Value<int> chapterIdx,
      Value<int> variantIndex,
      Value<String> filePath,
      Value<String> cacheKey,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$ImageAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $ImageAssetsTable> {
  $$ImageAssetsTableFilterComposer({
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

  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get variantIndex => $composableBuilder(
    column: $table.variantIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImageAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $ImageAssetsTable> {
  $$ImageAssetsTableOrderingComposer({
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

  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get variantIndex => $composableBuilder(
    column: $table.variantIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImageAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImageAssetsTable> {
  $$ImageAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<int> get chapterIdx => $composableBuilder(
    column: $table.chapterIdx,
    builder: (column) => column,
  );

  GeneratedColumn<int> get variantIndex => $composableBuilder(
    column: $table.variantIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ImageAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImageAssetsTable,
          ImageAsset,
          $$ImageAssetsTableFilterComposer,
          $$ImageAssetsTableOrderingComposer,
          $$ImageAssetsTableAnnotationComposer,
          $$ImageAssetsTableCreateCompanionBuilder,
          $$ImageAssetsTableUpdateCompanionBuilder,
          (
            ImageAsset,
            BaseReferences<_$AppDatabase, $ImageAssetsTable, ImageAsset>,
          ),
          ImageAsset,
          PrefetchHooks Function()
        > {
  $$ImageAssetsTableTableManager(_$AppDatabase db, $ImageAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImageAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImageAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImageAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<int> chapterIdx = const Value.absent(),
                Value<int> variantIndex = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> cacheKey = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImageAssetsCompanion(
                id: id,
                bookId: bookId,
                kind: kind,
                targetId: targetId,
                chapterIdx: chapterIdx,
                variantIndex: variantIndex,
                filePath: filePath,
                cacheKey: cacheKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                required String kind,
                required String targetId,
                required int chapterIdx,
                Value<int> variantIndex = const Value.absent(),
                required String filePath,
                required String cacheKey,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ImageAssetsCompanion.insert(
                id: id,
                bookId: bookId,
                kind: kind,
                targetId: targetId,
                chapterIdx: chapterIdx,
                variantIndex: variantIndex,
                filePath: filePath,
                cacheKey: cacheKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImageAssetsTable, ImageAsset>(table),
                  BaseReferences<_$AppDatabase, $ImageAssetsTable, ImageAsset>(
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

typedef $$ImageAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImageAssetsTable,
      ImageAsset,
      $$ImageAssetsTableFilterComposer,
      $$ImageAssetsTableOrderingComposer,
      $$ImageAssetsTableAnnotationComposer,
      $$ImageAssetsTableCreateCompanionBuilder,
      $$ImageAssetsTableUpdateCompanionBuilder,
      (
        ImageAsset,
        BaseReferences<_$AppDatabase, $ImageAssetsTable, ImageAsset>,
      ),
      ImageAsset,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ListeningSessionsTableTableManager get listeningSessions =>
      $$ListeningSessionsTableTableManager(_db, _db.listeningSessions);
  $$ProgressMarksTableTableManager get progressMarks =>
      $$ProgressMarksTableTableManager(_db, _db.progressMarks);
  $$BookMediaTableTableManager get bookMedia =>
      $$BookMediaTableTableManager(_db, _db.bookMedia);
  $$CompanionBooksTableTableManager get companionBooks =>
      $$CompanionBooksTableTableManager(_db, _db.companionBooks);
  $$BookChaptersTableTableManager get bookChapters =>
      $$BookChaptersTableTableManager(_db, _db.bookChapters);
  $$TranscriptSegmentsTableTableManager get transcriptSegments =>
      $$TranscriptSegmentsTableTableManager(_db, _db.transcriptSegments);
  $$EntityRowsTableTableManager get entityRows =>
      $$EntityRowsTableTableManager(_db, _db.entityRows);
  $$EntityVersionRowsTableTableManager get entityVersionRows =>
      $$EntityVersionRowsTableTableManager(_db, _db.entityVersionRows);
  $$JobsTableTableManager get jobs => $$JobsTableTableManager(_db, _db.jobs);
  $$LibraryBooksTableTableManager get libraryBooks =>
      $$LibraryBooksTableTableManager(_db, _db.libraryBooks);
  $$ImageAssetsTableTableManager get imageAssets =>
      $$ImageAssetsTableTableManager(_db, _db.imageAssets);
}
