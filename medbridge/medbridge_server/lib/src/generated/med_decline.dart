/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class MedDecline
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  MedDecline._({
    this.id,
    required this.patientId,
    required this.planItemId,
    required this.reason,
    this.note,
    this.questionId,
    DateTime? createdAt,
    this.undoneAt,
    this.response,
    this.responseNote,
    this.respondedBy,
    this.respondedAt,
    this.closedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory MedDecline({
    int? id,
    required int patientId,
    required int planItemId,
    required String reason,
    String? note,
    int? questionId,
    DateTime? createdAt,
    DateTime? undoneAt,
    String? response,
    String? responseNote,
    _is.UuidValue? respondedBy,
    DateTime? respondedAt,
    DateTime? closedAt,
  }) = _MedDeclineImpl;

  factory MedDecline.fromJson(Map<String, dynamic> jsonSerialization) {
    return MedDecline(
      id: jsonSerialization['id'] as int?,
      patientId: jsonSerialization['patientId'] as int,
      planItemId: jsonSerialization['planItemId'] as int,
      reason: jsonSerialization['reason'] as String,
      note: jsonSerialization['note'] as String?,
      questionId: jsonSerialization['questionId'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      undoneAt: jsonSerialization['undoneAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['undoneAt']),
      response: jsonSerialization['response'] as String?,
      responseNote: jsonSerialization['responseNote'] as String?,
      respondedBy: jsonSerialization['respondedBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['respondedBy'],
            ),
      respondedAt: jsonSerialization['respondedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['respondedAt'],
            ),
      closedAt: jsonSerialization['closedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['closedAt']),
    );
  }

  static final t = MedDeclineTable();

  static const db = MedDeclineRepository._();

  @override
  int? id;

  int patientId;

  int planItemId;

  String reason;

  String? note;

  int? questionId;

  DateTime createdAt;

  DateTime? undoneAt;

  String? response;

  String? responseNote;

  _is.UuidValue? respondedBy;

  DateTime? respondedAt;

  DateTime? closedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [MedDecline]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MedDecline copyWith({
    int? id,
    int? patientId,
    int? planItemId,
    String? reason,
    String? note,
    int? questionId,
    DateTime? createdAt,
    DateTime? undoneAt = const _is.$UndefinedDateTime(),
    String? response,
    String? responseNote,
    _is.UuidValue? respondedBy = const _is.$UndefinedUuidValue(),
    DateTime? respondedAt = const _is.$UndefinedDateTime(),
    DateTime? closedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MedDecline',
      if (id != null) 'id': id,
      'patientId': patientId,
      'planItemId': planItemId,
      'reason': reason,
      if (note != null) 'note': note,
      if (questionId != null) 'questionId': questionId,
      'createdAt': createdAt.toJson(),
      if (undoneAt != null) 'undoneAt': undoneAt?.toJson(),
      if (response != null) 'response': response,
      if (responseNote != null) 'responseNote': responseNote,
      if (respondedBy != null) 'respondedBy': respondedBy?.toJson(),
      if (respondedAt != null) 'respondedAt': respondedAt?.toJson(),
      if (closedAt != null) 'closedAt': closedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MedDecline',
      if (id != null) 'id': id,
      'patientId': patientId,
      'planItemId': planItemId,
      'reason': reason,
      if (note != null) 'note': note,
      if (questionId != null) 'questionId': questionId,
      'createdAt': createdAt.toJson(),
      if (undoneAt != null) 'undoneAt': undoneAt?.toJson(),
      if (response != null) 'response': response,
      if (responseNote != null) 'responseNote': responseNote,
      if (respondedBy != null) 'respondedBy': respondedBy?.toJson(),
      if (respondedAt != null) 'respondedAt': respondedAt?.toJson(),
      if (closedAt != null) 'closedAt': closedAt?.toJson(),
    };
  }

  static MedDeclineInclude include() {
    return MedDeclineInclude._();
  }

  static MedDeclineIncludeList includeList({
    _is.WhereExpressionBuilder<MedDeclineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedDeclineTable>? orderBy,
    _is.OrderByListBuilder<MedDeclineTable>? orderByList,
    MedDeclineInclude? include,
  }) {
    return MedDeclineIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MedDecline.t),
      orderByList: orderByList?.call(MedDecline.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MedDeclineImpl extends MedDecline {
  _MedDeclineImpl({
    int? id,
    required int patientId,
    required int planItemId,
    required String reason,
    String? note,
    int? questionId,
    DateTime? createdAt,
    DateTime? undoneAt,
    String? response,
    String? responseNote,
    _is.UuidValue? respondedBy,
    DateTime? respondedAt,
    DateTime? closedAt,
  }) : super._(
         id: id,
         patientId: patientId,
         planItemId: planItemId,
         reason: reason,
         note: note,
         questionId: questionId,
         createdAt: createdAt,
         undoneAt: undoneAt,
         response: response,
         responseNote: responseNote,
         respondedBy: respondedBy,
         respondedAt: respondedAt,
         closedAt: closedAt,
       );

  /// Returns a shallow copy of this [MedDecline]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MedDecline copyWith({
    Object? id = _Undefined,
    int? patientId,
    int? planItemId,
    String? reason,
    Object? note = _Undefined,
    Object? questionId = _Undefined,
    DateTime? createdAt,
    DateTime? undoneAt = const _is.$UndefinedDateTime(),
    Object? response = _Undefined,
    Object? responseNote = _Undefined,
    _is.UuidValue? respondedBy = const _is.$UndefinedUuidValue(),
    DateTime? respondedAt = const _is.$UndefinedDateTime(),
    DateTime? closedAt = const _is.$UndefinedDateTime(),
  }) {
    return MedDecline(
      id: id is int? ? id : this.id,
      patientId: patientId ?? this.patientId,
      planItemId: planItemId ?? this.planItemId,
      reason: reason ?? this.reason,
      note: note is String? ? note : this.note,
      questionId: questionId is int? ? questionId : this.questionId,
      createdAt: createdAt ?? this.createdAt,
      undoneAt: undoneAt is _is.UndefinedSentinel ? this.undoneAt : undoneAt,
      response: response is String? ? response : this.response,
      responseNote: responseNote is String? ? responseNote : this.responseNote,
      respondedBy: respondedBy is _is.UndefinedSentinel
          ? this.respondedBy
          : respondedBy,
      respondedAt: respondedAt is _is.UndefinedSentinel
          ? this.respondedAt
          : respondedAt,
      closedAt: closedAt is _is.UndefinedSentinel ? this.closedAt : closedAt,
    );
  }
}

class MedDeclineUpdateTable extends _is.UpdateTable<MedDeclineTable> {
  MedDeclineUpdateTable(super.table);

  _is.ColumnValue<int, int> patientId(int value) => _is.ColumnValue(
    table.patientId,
    value,
  );

  _is.ColumnValue<int, int> planItemId(int value) => _is.ColumnValue(
    table.planItemId,
    value,
  );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<String, String> note(String? value) => _is.ColumnValue(
    table.note,
    value,
  );

  _is.ColumnValue<int, int> questionId(int? value) => _is.ColumnValue(
    table.questionId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> undoneAt(DateTime? value) =>
      _is.ColumnValue(
        table.undoneAt,
        value,
      );

  _is.ColumnValue<String, String> response(String? value) => _is.ColumnValue(
    table.response,
    value,
  );

  _is.ColumnValue<String, String> responseNote(String? value) =>
      _is.ColumnValue(
        table.responseNote,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> respondedBy(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.respondedBy,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> respondedAt(DateTime? value) =>
      _is.ColumnValue(
        table.respondedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> closedAt(DateTime? value) =>
      _is.ColumnValue(
        table.closedAt,
        value,
      );
}

class MedDeclineTable extends _is.Table<int?> {
  MedDeclineTable({super.tableRelation}) : super(tableName: 'med_decline') {
    updateTable = MedDeclineUpdateTable(this);
    patientId = _is.ColumnInt(
      'patientId',
      this,
    );
    planItemId = _is.ColumnInt(
      'planItemId',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    note = _is.ColumnString(
      'note',
      this,
    );
    questionId = _is.ColumnInt(
      'questionId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    undoneAt = _is.ColumnDateTime(
      'undoneAt',
      this,
    );
    response = _is.ColumnString(
      'response',
      this,
    );
    responseNote = _is.ColumnString(
      'responseNote',
      this,
    );
    respondedBy = _is.ColumnUuid(
      'respondedBy',
      this,
    );
    respondedAt = _is.ColumnDateTime(
      'respondedAt',
      this,
    );
    closedAt = _is.ColumnDateTime(
      'closedAt',
      this,
    );
  }

  late final MedDeclineUpdateTable updateTable;

  late final _is.ColumnInt patientId;

  late final _is.ColumnInt planItemId;

  late final _is.ColumnString reason;

  late final _is.ColumnString note;

  late final _is.ColumnInt questionId;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime undoneAt;

  late final _is.ColumnString response;

  late final _is.ColumnString responseNote;

  late final _is.ColumnUuid respondedBy;

  late final _is.ColumnDateTime respondedAt;

  late final _is.ColumnDateTime closedAt;

  @override
  List<_is.Column> get columns => [
    id,
    patientId,
    planItemId,
    reason,
    note,
    questionId,
    createdAt,
    undoneAt,
    response,
    responseNote,
    respondedBy,
    respondedAt,
    closedAt,
  ];
}

class MedDeclineInclude extends _is.IncludeObject {
  MedDeclineInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => MedDecline.t;
}

class MedDeclineIncludeList extends _is.IncludeList {
  MedDeclineIncludeList._({
    _is.WhereExpressionBuilder<MedDeclineTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MedDecline.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => MedDecline.t;
}

class MedDeclineRepository {
  const MedDeclineRepository._();

  /// Returns a list of [MedDecline]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<MedDecline>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedDeclineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedDeclineTable>? orderBy,
    _is.OrderByListBuilder<MedDeclineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MedDecline>(
      where: where?.call(MedDecline.t),
      orderBy: orderBy?.call(MedDecline.t),
      orderByList: orderByList?.call(MedDecline.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MedDecline]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `MedDecline.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<MedDecline>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedDeclineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedDeclineTable>? orderBy,
    _is.OrderByListBuilder<MedDeclineTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MedDecline>(
      where: where?.call(MedDecline.t),
      orderBy: orderBy?.call(MedDecline.t),
      orderByList: orderByList?.call(MedDecline.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MedDecline] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<MedDecline?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedDeclineTable>? where,
    int? offset,
    _is.OrderByBuilder<MedDeclineTable>? orderBy,
    _is.OrderByListBuilder<MedDeclineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MedDecline>(
      where: where?.call(MedDecline.t),
      orderBy: orderBy?.call(MedDecline.t),
      orderByList: orderByList?.call(MedDecline.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MedDecline] by its [id] or null if no such row exists.
  Future<MedDecline?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MedDecline>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MedDecline]s in the list and returns the inserted rows.
  ///
  /// The returned [MedDecline]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedDecline>> insert(
    _is.DatabaseSession session,
    List<MedDecline> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MedDecline>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MedDecline] and returns the inserted row.
  ///
  /// The returned [MedDecline] will have its `id` field set.
  Future<MedDecline> insertRow(
    _is.DatabaseSession session,
    MedDecline row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MedDecline>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MedDecline]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [MedDecline]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedDecline>> upsert(
    _is.DatabaseSession session,
    List<MedDecline> rows, {
    required _is.ColumnSelections<MedDeclineTable> conflictColumns,
    _is.ColumnSelections<MedDeclineTable>? updateColumns,
    _is.WhereExpressionBuilder<MedDeclineTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MedDecline>(
      rows,
      conflictColumns: conflictColumns(MedDecline.t),
      updateColumns: updateColumns?.call(MedDecline.t),
      updateWhere: updateWhere?.call(MedDecline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MedDecline] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [MedDecline] will have its `id` field set.
  Future<MedDecline?> upsertRow(
    _is.DatabaseSession session,
    MedDecline row, {
    required _is.ColumnSelections<MedDeclineTable> conflictColumns,
    _is.ColumnSelections<MedDeclineTable>? updateColumns,
    _is.WhereExpressionBuilder<MedDeclineTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MedDecline>(
      row,
      conflictColumns: conflictColumns(MedDecline.t),
      updateColumns: updateColumns?.call(MedDecline.t),
      updateWhere: updateWhere?.call(MedDecline.t),
      transaction: transaction,
    );
  }

  /// Updates all [MedDecline]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedDecline>> update(
    _is.DatabaseSession session,
    List<MedDecline> rows, {
    _is.ColumnSelections<MedDeclineTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MedDecline>(
      rows,
      columns: columns?.call(MedDecline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MedDecline]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MedDecline> updateRow(
    _is.DatabaseSession session,
    MedDecline row, {
    _is.ColumnSelections<MedDeclineTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MedDecline>(
      row,
      columns: columns?.call(MedDecline.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MedDecline] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MedDecline?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<MedDeclineUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MedDecline>(
      id,
      columnValues: columnValues(MedDecline.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MedDecline]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedDecline>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MedDeclineUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MedDeclineTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MedDeclineTable>? orderBy,
    _is.OrderByListBuilder<MedDeclineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MedDecline>(
      columnValues: columnValues(MedDecline.t.updateTable),
      where: where(MedDecline.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MedDecline.t),
      orderByList: orderByList?.call(MedDecline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MedDecline]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedDecline>> delete(
    _is.DatabaseSession session,
    List<MedDecline> rows, {
    _is.OrderByBuilder<MedDeclineTable>? orderBy,
    _is.OrderByListBuilder<MedDeclineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MedDecline>(
      rows,
      orderBy: orderBy?.call(MedDecline.t),
      orderByList: orderByList?.call(MedDecline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MedDecline].
  Future<MedDecline> deleteRow(
    _is.DatabaseSession session,
    MedDecline row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MedDecline>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MedDecline>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MedDeclineTable> where,
    _is.OrderByBuilder<MedDeclineTable>? orderBy,
    _is.OrderByListBuilder<MedDeclineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MedDecline>(
      where: where(MedDecline.t),
      orderBy: orderBy?.call(MedDecline.t),
      orderByList: orderByList?.call(MedDecline.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MedDeclineTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MedDecline>(
      where: where?.call(MedDecline.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MedDecline] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MedDeclineTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MedDecline>(
      where: where(MedDecline.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
