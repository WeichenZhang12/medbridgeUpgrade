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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class MedDecline
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    _isc.UuidValue? respondedBy,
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
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      undoneAt: jsonSerialization['undoneAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['undoneAt']),
      response: jsonSerialization['response'] as String?,
      responseNote: jsonSerialization['responseNote'] as String?,
      respondedBy: jsonSerialization['respondedBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['respondedBy'],
            ),
      respondedAt: jsonSerialization['respondedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['respondedAt'],
            ),
      closedAt: jsonSerialization['closedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['closedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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

  _isc.UuidValue? respondedBy;

  DateTime? respondedAt;

  DateTime? closedAt;

  /// Returns a shallow copy of this [MedDecline]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MedDecline copyWith({
    int? id,
    int? patientId,
    int? planItemId,
    String? reason,
    String? note,
    int? questionId,
    DateTime? createdAt,
    DateTime? undoneAt = const _isc.$UndefinedDateTime(),
    String? response,
    String? responseNote,
    _isc.UuidValue? respondedBy = const _isc.$UndefinedUuidValue(),
    DateTime? respondedAt = const _isc.$UndefinedDateTime(),
    DateTime? closedAt = const _isc.$UndefinedDateTime(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
    _isc.UuidValue? respondedBy,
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
  @_isc.useResult
  @override
  MedDecline copyWith({
    Object? id = _Undefined,
    int? patientId,
    int? planItemId,
    String? reason,
    Object? note = _Undefined,
    Object? questionId = _Undefined,
    DateTime? createdAt,
    DateTime? undoneAt = const _isc.$UndefinedDateTime(),
    Object? response = _Undefined,
    Object? responseNote = _Undefined,
    _isc.UuidValue? respondedBy = const _isc.$UndefinedUuidValue(),
    DateTime? respondedAt = const _isc.$UndefinedDateTime(),
    DateTime? closedAt = const _isc.$UndefinedDateTime(),
  }) {
    return MedDecline(
      id: id is int? ? id : this.id,
      patientId: patientId ?? this.patientId,
      planItemId: planItemId ?? this.planItemId,
      reason: reason ?? this.reason,
      note: note is String? ? note : this.note,
      questionId: questionId is int? ? questionId : this.questionId,
      createdAt: createdAt ?? this.createdAt,
      undoneAt: undoneAt is _isc.UndefinedSentinel ? this.undoneAt : undoneAt,
      response: response is String? ? response : this.response,
      responseNote: responseNote is String? ? responseNote : this.responseNote,
      respondedBy: respondedBy is _isc.UndefinedSentinel
          ? this.respondedBy
          : respondedBy,
      respondedAt: respondedAt is _isc.UndefinedSentinel
          ? this.respondedAt
          : respondedAt,
      closedAt: closedAt is _isc.UndefinedSentinel ? this.closedAt : closedAt,
    );
  }
}
