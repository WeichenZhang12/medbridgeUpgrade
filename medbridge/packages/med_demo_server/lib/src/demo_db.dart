import 'dart:convert';

import 'package:medbridge_client/medbridge_client.dart';

/// One demo account. Stands in for the server's auth user + email account.
class DemoUser {
  /// Creates a demo user.
  DemoUser({required this.id, required this.email, required this.roles});

  /// Restores a user from [toJson] output.
  factory DemoUser.fromJson(Map<String, dynamic> j) => DemoUser(
    id: UuidValue.fromString(j['id'] as String),
    email: j['email'] as String,
    roles: {for (final Object? r in j['roles'] as List) '$r'},
  );

  /// The auth user id.
  final UuidValue id;

  /// The sign-in email (lower case).
  final String email;

  /// Role names (auth-user scopes on the real server).
  final Set<String> roles;

  /// JSON form for storage.
  Map<String, dynamic> toJson() => {
    'id': id.uuid,
    'email': email,
    'roles': roles.toList()..sort(),
  };
}

/// Every table the demo needs, held in memory and saved as one JSON
/// document. Mirrors the server tables one for one (A6), minus audit logs.
class DemoDb {
  /// An empty database.
  DemoDb();

  /// Restores a database from [toJson] output.
  factory DemoDb.fromJson(Map<String, dynamic> j) {
    List<T> rows<T>(String key, T Function(Map<String, dynamic>) from) => [
      for (final Object? r in (j[key] as List?) ?? const [])
        from(r! as Map<String, dynamic>),
    ];
    return DemoDb()
      ..nextId = j['nextId'] as int
      ..users.addAll(rows('users', DemoUser.fromJson))
      ..otpRequests.addAll(
        ((j['otpRequests'] as Map?) ?? const {}).map(
          (k, v) => MapEntry('$k', '$v'),
        ),
      )
      ..patients.addAll(rows('patients', Patient.fromJson))
      ..links.addAll(rows('links', CareLink.fromJson))
      ..plans.addAll(rows('plans', DischargePlan.fromJson))
      ..items.addAll(rows('items', PlanItemRow.fromJson))
      ..schedules.addAll(rows('schedules', DoseSchedule.fromJson))
      ..events.addAll(rows('events', DoseEvent.fromJson))
      ..scans.addAll(rows('scans', BottleScan.fromJson))
      ..recons.addAll(rows('recons', ReconRow.fromJson))
      ..questions.addAll(rows('questions', Question.fromJson))
      ..alerts.addAll(rows('alerts', Alert.fromJson))
      ..declines.addAll(rows('declines', MedDecline.fromJson));
  }

  /// Restores a database from a JSON string.
  factory DemoDb.decode(String json) =>
      DemoDb.fromJson(jsonDecode(json) as Map<String, dynamic>);

  /// Next row id. One counter for every table keeps ids unique and simple.
  int nextId = 1;

  /// Hands out the next row id.
  int newId() => nextId++;

  /// Demo accounts.
  final List<DemoUser> users = [];

  /// Pending sign-in requests: request id → email.
  final Map<String, String> otpRequests = {};

  /// `patient` table.
  final List<Patient> patients = [];

  /// `care_link` table.
  final List<CareLink> links = [];

  /// `discharge_plan` table.
  final List<DischargePlan> plans = [];

  /// `plan_item` table.
  final List<PlanItemRow> items = [];

  /// `dose_schedule` table.
  final List<DoseSchedule> schedules = [];

  /// `dose_event` table.
  final List<DoseEvent> events = [];

  /// `bottle_scan` table.
  final List<BottleScan> scans = [];

  /// `recon` table.
  final List<ReconRow> recons = [];

  /// `question` table.
  final List<Question> questions = [];

  /// `alert` table.
  final List<Alert> alerts = [];

  /// `med_decline` table (F12).
  final List<MedDecline> declines = [];

  /// JSON form for storage.
  Map<String, dynamic> toJson() => {
    'nextId': nextId,
    'users': [for (final u in users) u.toJson()],
    'otpRequests': otpRequests,
    'patients': [for (final r in patients) r.toJson()],
    'links': [for (final r in links) r.toJson()],
    'plans': [for (final r in plans) r.toJson()],
    'items': [for (final r in items) r.toJson()],
    'schedules': [for (final r in schedules) r.toJson()],
    'events': [for (final r in events) r.toJson()],
    'scans': [for (final r in scans) r.toJson()],
    'recons': [for (final r in recons) r.toJson()],
    'questions': [for (final r in questions) r.toJson()],
    'alerts': [for (final r in alerts) r.toJson()],
    'declines': [for (final r in declines) r.toJson()],
  };

  /// JSON string for storage.
  String encode() => jsonEncode(toJson());
}

/// Replaces the row with the same id in [rows] (or appends it).
T upsert<T>(List<T> rows, T row, int? Function(T) idOf) {
  final i = rows.indexWhere((r) => idOf(r) == idOf(row));
  i < 0 ? rows.add(row) : rows[i] = row;
  return row;
}
