import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:med_core/med_core.dart' as core;
import 'package:med_demo_server/src/adapters.dart';
import 'package:med_demo_server/src/demo_db.dart';
import 'package:med_demo_server/src/demo_seed.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as idp;

/// Where the demo database is saved. The browser build uses localStorage,
/// which both web apps share because they are served from one origin.
abstract interface class DemoStorage {
  /// The saved database, or `null` the first time.
  Future<String?> read();

  /// Saves the database.
  Future<void> write(String json);

  /// Deletes the saved database (the "Reset demo" button).
  Future<void> clear();
}

/// The fixed sign-in code. Shown on the sign-in screen; no email is sent.
const demoSignInCode = '123456';

/// App roles, as on the server (`core/access.dart`).
abstract final class Roles {
  /// A patient.
  static const patient = 'patient';

  /// A caregiver.
  static const caregiver = 'caregiver';

  /// A pharmacist: can verify and edit plans.
  static const pharmacist = 'pharmacist';

  /// Roles that may use the clinician dashboard.
  static const Set<String> clinicianRoles = {pharmacist, 'clinician', 'pcp'};
}

const Set<CareRole> _anyCareRole = {
  CareRole.caregiver,
  CareRole.pharmacist,
  CareRole.clinician,
  CareRole.pcp,
};

const Set<CareRole> _clinicalCareRoles = {
  CareRole.pharmacist,
  CareRole.clinician,
  CareRole.pcp,
};

/// The MedBridge server, re-implemented to run inside the browser for the
/// GitHub Pages demo. Same endpoints, same access rules (A10), same
/// reconcile + safety overlay from med_core. Each call loads the database
/// from [storage], runs, and saves it, so the patient app and the dashboard
/// (two apps on one origin) see each other's changes.
class DemoServer {
  /// Creates a server over [storage]; [lexiconTsv] seeds the first run.
  DemoServer(this.storage, {required this.lexiconTsv});

  /// Persistence.
  final DemoStorage storage;

  /// The RxNorm lexicon (med_core asset), used to parse the seed papers.
  final String lexiconTsv;

  Future<void> _queue = Future.value();
  static final _random = Random();

  /// Runs one endpoint call as [caller]. Calls are serialized.
  Future<Object?> handle(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    UuidValue? caller,
  }) {
    final done = Completer<Object?>();
    _queue = _queue.then((_) async {
      try {
        final db = await _load();
        final result = _dispatch(db, endpoint, method, args, caller);
        await storage.write(db.encode());
        done.complete(result);
      } on Object catch (e, s) {
        done.completeError(e, s);
      }
    });
    return done.future;
  }

  /// Wipes the saved data; the next call re-seeds.
  Future<void> reset() async {
    await _queue;
    await storage.clear();
  }

  Future<DemoDb> _load() async {
    final saved = await storage.read();
    if (saved != null) return DemoDb.decode(saved);
    return seedDemoDb(core.Lexicon.fromTsv(lexiconTsv));
  }

  Object? _dispatch(
    DemoDb db,
    String endpoint,
    String method,
    Map<String, dynamic> a,
    UuidValue? caller,
  ) {
    // Sign-in and session calls need no caller.
    switch ((endpoint, method)) {
      case ('emailIdp', 'hasAccount'):
        return true;
      case ('emailIdp', 'startOtpLogin'):
        return _startOtp(db, a['email'] as String);
      case ('emailIdp', 'verifyOtpLoginCode'):
        return _verifyOtp(
          db,
          a['otpLoginRequestId'] as UuidValue,
          a['verificationCode'] as String,
        );
      case ('emailIdp', 'finishOtpLogin' || 'finishOtpRegistration'):
        return _finishOtp(db, a['otpLoginToken'] as String);
      case ('serverpod_auth_core.status', 'isSignedIn'):
        return caller != null;
      case ('serverpod_auth_core.status', _):
        return null; // sign-out: the client clears its own session
    }
    final s = _Session(db, caller);
    return switch ((endpoint, method)) {
      ('patient', 'me') => s.me(),
      ('patient', 'register') => s.register(
        a['role'] as String,
        a['firstName'] as String,
        a['lang'] as String,
        a['utcOffsetMin'] as int,
      ),
      ('patient', 'updatePrefs') => s.updatePrefs(
        a['lang'] as String,
        a['utcOffsetMin'] as int,
        a['firstName'] as String?,
      ),
      ('patient', 'setAllergies') => s.setAllergies(
        (a['allergies'] as List).cast<String>(),
      ),
      ('plan', 'uploadDraft') => s.uploadDraft(a['draft'] as PlanDraftInput),
      ('plan', 'confirm') => s.confirm(a['planId'] as int),
      ('plan', 'get') => s.planGet(a['patientId'] as int?),
      ('plan', 'verify') => s.verify(a['planId'] as int),
      ('plan', 'editItem') => s.editItem(
        a['itemId'] as int,
        a['input'] as PlanItemInput,
      ),
      ('scan', 'submit') => s.submitScan(a['input'] as ScanInput),
      ('scan', 'history') => s.history(a['patientId'] as int?),
      ('scan', 'setAside') => s.setAside(a['scanId'] as int),
      ('schedule', 'get') => s.scheduleGet(a['patientId'] as int?),
      ('schedule', 'logDose') => s.logDose(
        a['scheduleId'] as int,
        a['dueAt'] as DateTime,
        a['state'] as DoseState,
      ),
      ('schedule', 'decline') => s.decline(
        a['planItemId'] as int,
        a['reason'] as String,
        a['note'] as String?,
      ),
      ('schedule', 'undoDecline') => s.undoDecline(a['declineId'] as int),
      ('schedule', 'declines') => s.declinesList(a['patientId'] as int?),
      ('questions', 'list') => s.questionsList(a['patientId'] as int?),
      ('questions', 'add') => s.questionsAdd(
        a['text'] as String,
        a['patientId'] as int?,
      ),
      ('questions', 'answer') => s.answer(
        a['questionId'] as int,
        a['text'] as String,
      ),
      ('care', 'createInvite') => s.createInvite(a['role'] as CareRole),
      ('care', 'acceptInvite') => s.acceptInvite(a['code'] as String),
      ('care', 'revoke') => s.revoke(a['linkId'] as int),
      ('care', 'links') => s.careLinks(),
      ('dashboard', 'patients') => s.dashPatients(),
      ('dashboard', 'flagged') => s.dashFlagged(),
      ('dashboard', 'summary') => s.dashSummary(a['patientId'] as int),
      ('dashboard', 'respondDecline') => s.respondDecline(
        a['declineId'] as int,
        a['response'] as String,
        a['note'] as String?,
      ),
      ('dashboard', 'resolveFlag') => s.resolveFlag(
        a['reconId'] as int,
        a['note'] as String,
      ),
      ('alerts', 'list') => s.alertsList(a['patientId'] as int?),
      ('alerts', 'ack') => s.alertsAck(a['alertId'] as int),
      _ => throw AccessDeniedException(
        message: 'Not available in the browser demo.',
      ),
    };
  }

  // Sign-in (stands in for the email one-time-code IdP) -------------------

  UuidValue _startOtp(DemoDb db, String email) {
    final normalized = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      throw idp.EmailAccountRequestException(
        reason: idp.EmailAccountRequestExceptionReason.policyViolation,
      );
    }
    final id = randomUuid();
    db.otpRequests[id.uuid] = normalized;
    return id;
  }

  idp.EmailAccountOtpVerificationResult _verifyOtp(
    DemoDb db,
    UuidValue requestId,
    String code,
  ) {
    final email = db.otpRequests[requestId.uuid];
    if (email == null || code.trim() != demoSignInCode) {
      throw idp.EmailAccountRequestException(
        reason: idp.EmailAccountRequestExceptionReason.invalid,
      );
    }
    db.otpRequests.remove(requestId.uuid);
    return idp.EmailAccountOtpVerificationResult(
      token: 'otp:$email',
      accountExists: db.users.any((u) => u.email == email),
      allowPassword: false,
    );
  }

  idp.AuthSuccess _finishOtp(DemoDb db, String token) {
    if (!token.startsWith('otp:')) {
      throw idp.EmailAccountRequestException(
        reason: idp.EmailAccountRequestExceptionReason.invalid,
      );
    }
    final email = token.substring(4);
    var user = db.users.where((u) => u.email == email).firstOrNull;
    if (user == null) {
      user = DemoUser(id: randomUuid(), email: email, roles: {});
      db.users.add(user);
    }
    return idp.AuthSuccess(
      authStrategy: 'session',
      token: 'demo:${user.id.uuid}',
      authUserId: user.id,
      scopeNames: user.roles,
    );
  }

  /// A random version-4 UUID.
  static UuidValue randomUuid() {
    final b = List<int>.generate(16, (_) => _random.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();
    return UuidValue.fromString(
      '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}',
    );
  }
}

DateTime _now() => DateTime.now().toUtc();

/// One authenticated call. Ports of the server endpoints, with the same
/// access checks (`requireLink`, `requireRole`).
class _Session {
  _Session(this.db, this.caller);
  final DemoDb db;
  final UuidValue? caller;

  // Access (port of core/access.dart) -------------------------------------

  UuidValue get uid {
    final c = caller;
    if (c == null || !db.users.any((u) => u.id == c)) {
      throw AccessDeniedException(message: 'Sign in first.');
    }
    return c;
  }

  DemoUser get user => db.users.firstWhere((u) => u.id == uid);

  Set<String> get roles => user.roles;

  void requireRole(Set<String> allowed) {
    if (!roles.any(allowed.contains)) {
      throw AccessDeniedException(message: 'Your account cannot do this.');
    }
  }

  Patient requireLink({int? patientId, Set<CareRole> roles = const {}}) {
    final me = uid;
    if (patientId == null) {
      final own = db.patients.where((p) => p.userId == me).firstOrNull;
      if (own == null) {
        throw AccessDeniedException(message: 'No patient profile yet.');
      }
      return own;
    }
    final patient = db.patients.where((p) => p.id == patientId).firstOrNull;
    if (patient == null) throw AccessDeniedException(message: 'Not found.');
    if (patient.userId == me) return patient;
    final link = db.links
        .where(
          (l) =>
              l.patientId == patientId &&
              l.userId == me &&
              l.status == LinkStatus.active,
        )
        .firstOrNull;
    if (link == null || !roles.contains(link.role)) {
      throw AccessDeniedException(
        message: 'You are not linked to this patient.',
      );
    }
    return patient;
  }

  // patient ---------------------------------------------------------------

  MeView me() {
    final me = uid;
    final patient = db.patients.where((p) => p.userId == me).firstOrNull;
    final linkedIds = {
      for (final l in db.links)
        if (l.userId == me && l.status == LinkStatus.active) l.patientId,
    };
    final linked = [
      for (final p in db.patients)
        if (linkedIds.contains(p.id)) p,
    ]..sort((a, b) => a.firstName.compareTo(b.firstName));
    return MeView(
      patient: patient,
      roles: roles.toList()..sort(),
      linkedPatients: linked,
    );
  }

  MeView register(String role, String firstName, String lang, int offset) {
    if (role != Roles.patient && role != Roles.caregiver) {
      throw AccessDeniedException(message: 'Choose patient or caregiver.');
    }
    user.roles.add(role);
    if (role == Roles.patient) {
      final existing = db.patients.where((p) => p.userId == uid).firstOrNull;
      upsert(
        db.patients,
        Patient(
          id: existing?.id ?? db.newId(),
          userId: uid,
          firstName: firstName.trim().isEmpty ? 'Patient' : firstName.trim(),
          lang: lang,
          utcOffsetMin: offset,
          allergiesJson: existing?.allergiesJson ?? '[]',
        ),
        (p) => p.id,
      );
    }
    return me();
  }

  Patient updatePrefs(String lang, int offset, String? firstName) {
    final p = requireLink();
    return upsert(
      db.patients,
      p.copyWith(
        lang: lang,
        utcOffsetMin: offset,
        firstName: firstName ?? p.firstName,
      ),
      (p) => p.id,
    );
  }

  Patient setAllergies(List<String> allergies) {
    final p = requireLink();
    final terms = {
      for (final a in allergies)
        if (a.trim().isNotEmpty) a.trim().toLowerCase(),
    }.toList()..sort();
    return upsert(
      db.patients,
      p.copyWith(allergiesJson: jsonEncode(terms)),
      (p) => p.id,
    );
  }

  // plan ------------------------------------------------------------------

  PlanView uploadDraft(PlanDraftInput draft) {
    final patient = requireLink();
    final plan = DischargePlan(
      id: db.newId(),
      patientId: patient.id!,
      dischargeDate: draft.dischargeDate,
      allergiesJson: encodeList({
        ...draft.allergies.map((a) => a.toLowerCase()),
        ...decodeList(patient.allergiesJson),
      }),
      unrecognizedJson: jsonEncode(draft.unrecognized),
    );
    db.plans.add(plan);
    final rows = [
      for (final i in draft.items)
        planItemRowFromInput(i, plan.id!).copyWith(id: db.newId()),
    ];
    db.items.addAll(rows);
    return PlanView(plan: plan, items: rows);
  }

  PlanView confirm(int planId) {
    final patient = requireLink();
    final plan = db.plans.where((p) => p.id == planId).firstOrNull;
    if (plan == null || plan.patientId != patient.id) {
      throw AccessDeniedException(message: 'Not your plan.');
    }
    final updated = upsert(
      db.plans,
      plan.copyWith(status: PlanStatus.unverified),
      (p) => p.id,
    );
    final view = PlanView(plan: updated, items: itemsOf(db, planId));
    syncSchedules(db, view);
    return view;
  }

  PlanView? planGet(int? patientId) {
    final patient = requireLink(patientId: patientId, roles: _anyCareRole);
    return latestPlan(db, patient.id!);
  }

  PlanView verify(int planId) {
    requireRole({Roles.pharmacist});
    final plan = db.plans.where((p) => p.id == planId).firstOrNull;
    if (plan == null) throw AccessDeniedException(message: 'Not found.');
    requireLink(patientId: plan.patientId, roles: {CareRole.pharmacist});
    final updated = upsert(
      db.plans,
      plan.copyWith(
        status: PlanStatus.verified,
        verifiedBy: uid,
        verifiedAt: _now(),
      ),
      (p) => p.id,
    );
    return PlanView(plan: updated, items: itemsOf(db, planId));
  }

  PlanItemRow editItem(int itemId, PlanItemInput input) {
    requireRole({Roles.pharmacist});
    final row = db.items.where((i) => i.id == itemId).firstOrNull;
    if (row == null) throw AccessDeniedException(message: 'Not found.');
    final plan = db.plans.firstWhere((p) => p.id == row.planId);
    requireLink(patientId: plan.patientId, roles: {CareRole.pharmacist});
    final updated = upsert(
      db.items,
      planItemRowFromInput(input, row.planId).copyWith(id: row.id),
      (i) => i.id,
    );
    if (plan.status != PlanStatus.draft) {
      syncSchedules(db, PlanView(plan: plan, items: itemsOf(db, plan.id!)));
    }
    return updated;
  }

  // scan ------------------------------------------------------------------

  ReconOutcome submitScan(ScanInput input) =>
      submitScanFor(db, requireLink(), input);

  List<ScanHistoryEntry> history(int? patientId) {
    final p = requireLink(patientId: patientId, roles: _anyCareRole);
    return historyFor(db, p.id!);
  }

  BottleScan setAside(int scanId) {
    final patient = requireLink();
    final scan = db.scans.where((s) => s.id == scanId).firstOrNull;
    if (scan == null || scan.patientId != patient.id) {
      throw AccessDeniedException(message: 'Not your scan.');
    }
    return upsert(db.scans, scan.copyWith(setAside: true), (s) => s.id);
  }

  // schedule --------------------------------------------------------------

  List<ScheduleView> scheduleGet(int? patientId) {
    final patient = requireLink(patientId: patientId, roles: _anyCareRole);
    final view = latestPlan(db, patient.id!);
    if (view == null || view.items.isEmpty) return [];
    final byId = {for (final i in view.items) i.id!: i};
    final since = _now().subtract(const Duration(hours: 48));
    final schedules = [
      for (final s in db.schedules)
        if (byId.containsKey(s.planItemId)) s,
    ]..sort((a, b) => a.planItemId.compareTo(b.planItemId));
    return [
      for (final s in schedules)
        ScheduleView(
          schedule: s,
          item: byId[s.planItemId]!,
          events: [
            for (final e in db.events)
              if (e.scheduleId == s.id && e.dueAt.isAfter(since)) e,
          ]..sort((a, b) => a.dueAt.compareTo(b.dueAt)),
        ),
    ];
  }

  DoseEvent logDose(int scheduleId, DateTime dueAt, DoseState state) {
    final patient = requireLink();
    final schedule = db.schedules.where((s) => s.id == scheduleId).firstOrNull;
    final item = schedule == null
        ? null
        : db.items.where((i) => i.id == schedule.planItemId).firstOrNull;
    final plan = item == null
        ? null
        : db.plans.where((p) => p.id == item.planId).firstOrNull;
    if (plan == null || plan.patientId != patient.id) {
      throw AccessDeniedException(message: 'Not your schedule.');
    }
    final due = dueAt.toUtc();
    final existing = db.events
        .where(
          (e) => e.scheduleId == scheduleId && e.dueAt.isAtSameMomentAs(due),
        )
        .firstOrNull;
    return upsert(
      db.events,
      DoseEvent(
        id: existing?.id ?? db.newId(),
        scheduleId: scheduleId,
        dueAt: due,
        state: state,
        loggedAt: _now(),
      ),
      (e) => e.id,
    );
  }

  // F12: "I don't plan to take this" -----------------------------------------

  static const _declineReasons = {
    'side_effects',
    'cost',
    'not_needed',
    'other',
  };
  static const _declinableActions = {'keep', 'change', 'start'};

  MedDecline decline(int planItemId, String reason, String? note) {
    final patient = requireLink();
    if (!_declineReasons.contains(reason)) {
      throw AccessDeniedException(message: 'Choose a reason.');
    }
    final view = latestPlan(db, patient.id!);
    final item = view?.items.where((i) => i.id == planItemId).firstOrNull;
    if (view == null || item == null) {
      throw AccessDeniedException(message: 'Not on your current plan.');
    }
    if (view.plan.status == PlanStatus.draft) {
      throw AccessDeniedException(message: 'Confirm your plan first.');
    }
    if (!_declinableActions.contains(item.action)) {
      throw AccessDeniedException(
        message: 'This medicine is already stopped or paused.',
      );
    }
    final standing = db.declines
        .where(
          (d) =>
              d.planItemId == planItemId &&
              d.undoneAt == null &&
              d.closedAt == null,
        )
        .firstOrNull;
    if (standing != null) return standing;
    final cleanNote = _cleanNote(note);
    final question = Question(
      id: db.newId(),
      patientId: patient.id!,
      text: declineQuestionText(item.name, reason, cleanNote),
      source: 'auto',
    );
    db.questions.add(question);
    final row = MedDecline(
      id: db.newId(),
      patientId: patient.id!,
      planItemId: planItemId,
      reason: reason,
      note: cleanNote,
      questionId: question.id,
    );
    db.declines.add(row);
    raiseAlert(
      db,
      patient,
      type: 'med_declined',
      sev: 'amber',
      dedupeKey: 'declined:${row.id}',
    );
    syncSchedules(db, view);
    return row;
  }

  MedDecline undoDecline(int declineId) {
    final patient = requireLink();
    final row = db.declines.where((d) => d.id == declineId).firstOrNull;
    if (row == null || row.patientId != patient.id) {
      throw AccessDeniedException(message: 'Not found.');
    }
    if (row.undoneAt != null || row.closedAt != null) return row;
    final updated = upsert(
      db.declines,
      row.copyWith(undoneAt: _now()),
      (d) => d.id,
    );
    final view = latestPlan(db, patient.id!);
    if (view != null) syncSchedules(db, view);
    return updated;
  }

  static const _declineResponses = {'keep_taking', 'agree_stop', 'contacted'};

  /// Port of `DeclineService.respond`.
  MedDecline respondDecline(int declineId, String response, String? note) {
    requireRole(Roles.clinicianRoles);
    final row = db.declines.where((d) => d.id == declineId).firstOrNull;
    if (row == null) throw AccessDeniedException(message: 'Not found.');
    requireLink(patientId: row.patientId, roles: _clinicalCareRoles);
    if (!_declineResponses.contains(response)) {
      throw AccessDeniedException(message: 'Choose a response.');
    }
    if (row.undoneAt != null || row.closedAt != null) {
      throw AccessDeniedException(message: 'This is no longer open.');
    }
    final cleanNote = _cleanNote(note);
    if (response == 'keep_taking' && cleanNote == null) {
      throw AccessDeniedException(
        message: 'Say why they should keep taking it.',
      );
    }
    if (response == 'agree_stop') requireRole({Roles.pharmacist});
    final now = _now();
    if (response == 'agree_stop') {
      final item = db.items.where((i) => i.id == row.planItemId).firstOrNull;
      if (item == null) throw AccessDeniedException(message: 'Not found.');
      upsert(db.items, item.copyWith(action: 'stop'), (i) => i.id);
    }
    final q = db.questions.where((q) => q.id == row.questionId).firstOrNull;
    if (q != null) {
      upsert(
        db.questions,
        q.copyWith(
          status: QuestionStatus.answered,
          answer: declineAnswerText(response, cleanNote),
          answeredBy: uid,
          answeredAt: now,
        ),
        (x) => x.id,
      );
    }
    final updated = upsert(
      db.declines,
      row.copyWith(
        response: response,
        responseNote: cleanNote,
        respondedBy: uid,
        respondedAt: now,
        closedAt: response == 'agree_stop' ? now : null,
      ),
      (d) => d.id,
    );
    if (response == 'agree_stop') {
      final view = latestPlan(db, row.patientId);
      if (view != null) syncSchedules(db, view);
    }
    return updated;
  }

  static String? _cleanNote(String? note) {
    final trimmed = note?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.substring(0, trimmed.length.clamp(0, 500));
  }

  List<MedDecline> declinesList(int? patientId) {
    final p = requireLink(patientId: patientId, roles: _anyCareRole);
    return activeDeclines(db, p.id!);
  }

  // questions -------------------------------------------------------------

  List<Question> questionsList(int? patientId) {
    final p = requireLink(patientId: patientId, roles: _anyCareRole);
    return [
      for (final q in db.questions)
        if (q.patientId == p.id) q,
    ]..sort((a, b) {
      final c = a.status.index.compareTo(b.status.index);
      return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
    });
  }

  Question questionsAdd(String text, int? patientId) {
    final patient = requireLink(
      patientId: patientId,
      roles: {CareRole.caregiver},
    );
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw AccessDeniedException(message: 'Write a question first.');
    }
    final q = Question(
      id: db.newId(),
      patientId: patient.id!,
      text: trimmed,
      source: patient.userId == uid ? 'patient' : 'caregiver',
      askedBy: uid,
    );
    db.questions.add(q);
    return q;
  }

  Question answer(int questionId, String text) {
    requireRole(Roles.clinicianRoles);
    final q = db.questions.where((q) => q.id == questionId).firstOrNull;
    if (q == null) throw AccessDeniedException(message: 'Not found.');
    requireLink(patientId: q.patientId, roles: _clinicalCareRoles);
    return upsert(
      db.questions,
      q.copyWith(
        status: QuestionStatus.answered,
        answer: text.trim(),
        answeredBy: uid,
        answeredAt: _now(),
      ),
      (q) => q.id,
    );
  }

  // care ------------------------------------------------------------------

  static const _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  CareLink createInvite(CareRole role) {
    final patient = requireLink();
    final rnd = Random();
    final code = List.generate(
      8,
      (_) => _alphabet[rnd.nextInt(_alphabet.length)],
    ).join();
    final link = CareLink(
      id: db.newId(),
      patientId: patient.id!,
      role: role,
      inviteCode: code,
    );
    db.links.add(link);
    return link;
  }

  CareLink acceptInvite(String code) {
    final normalized = code.trim().toUpperCase().replaceAll(' ', '');
    final link = db.links
        .where(
          (l) => l.inviteCode == normalized && l.status == LinkStatus.pending,
        )
        .firstOrNull;
    if (link == null) {
      throw AccessDeniedException(message: 'That code is not valid.');
    }
    if (link.role == CareRole.caregiver) {
      user.roles.add(Roles.caregiver);
    } else if (!roles.contains(link.role.name)) {
      throw AccessDeniedException(
        message: 'This code is for a ${link.role.name} account.',
      );
    }
    return upsert(
      db.links,
      link.copyWith(userId: uid, status: LinkStatus.active),
      (l) => l.id,
    );
  }

  CareLink revoke(int linkId) {
    final patient = requireLink();
    final link = db.links.where((l) => l.id == linkId).firstOrNull;
    if (link == null || link.patientId != patient.id) {
      throw AccessDeniedException(message: 'Not your link.');
    }
    return upsert(
      db.links,
      link.copyWith(status: LinkStatus.revoked),
      (l) => l.id,
    );
  }

  List<CareLink> careLinks() {
    final me = uid;
    final own = db.patients.where((p) => p.userId == me).firstOrNull;
    return [
      for (final l in db.links)
        if ((own != null ? l.patientId == own.id : l.userId == me) &&
            l.status != LinkStatus.revoked)
          l,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // dashboard -------------------------------------------------------------

  List<int> _linkedPatientIds() {
    requireRole(Roles.clinicianRoles);
    return [
      for (final l in db.links)
        if (l.userId == uid &&
            l.status == LinkStatus.active &&
            l.role != CareRole.caregiver)
          l.patientId,
    ];
  }

  Patient _patient(int id) => db.patients.firstWhere((p) => p.id == id);

  List<PatientSummary> dashPatients() {
    final out = <PatientSummary>[];
    for (final id in _linkedPatientIds()) {
      final p = _patient(id);
      final history = historyFor(db, id);
      final plan = latestPlan(db, id);
      bool unresolved(ScanHistoryEntry e, String sev) =>
          e.recon.sev == sev && e.recon.resolvedNote == null;
      out.add(
        PatientSummary(
          patientId: id,
          firstName: p.firstName,
          birthYear: p.birthYear,
          planId: plan?.plan.id,
          planStatus: plan?.plan.status.name,
          redCount: history.where((e) => unresolved(e, 'red')).length,
          amberCount: history.where((e) => unresolved(e, 'amber')).length,
          openQuestions: db.questions
              .where(
                (q) => q.patientId == id && q.status == QuestionStatus.open,
              )
              .length,
          lastScanAt: history.isEmpty ? null : history.first.scan.scannedAt,
          declinedCount: activeDeclines(
            db,
            id,
          ).where((d) => d.response == null).length,
        ),
      );
    }
    return out..sort((a, b) {
      final c = b.redCount.compareTo(a.redCount);
      return c != 0 ? c : b.amberCount.compareTo(a.amberCount);
    });
  }

  List<FlaggedScan> dashFlagged() {
    final out = <FlaggedScan>[];
    for (final id in _linkedPatientIds()) {
      final p = _patient(id);
      for (final e in historyFor(db, id)) {
        if (e.recon.sev != 'red' && e.recon.sev != 'amber') continue;
        out.add(
          FlaggedScan(
            reconId: e.recon.id!,
            patientId: id,
            patientName: p.firstName,
            scanName: e.scan.name,
            status: e.recon.status,
            reason: e.recon.reason,
            sev: e.recon.sev,
            createdAt: e.recon.createdAt,
            resolvedNote: e.recon.resolvedNote,
          ),
        );
      }
    }
    return out..sort((a, b) {
      final c = (b.sev == 'red' ? 1 : 0).compareTo(a.sev == 'red' ? 1 : 0);
      return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
    });
  }

  PcpSummary dashSummary(int patientId) {
    requireRole(Roles.clinicianRoles);
    final p = requireLink(patientId: patientId, roles: _clinicalCareRoles);
    return PcpSummary(
      patient: p,
      plan: latestPlan(db, patientId),
      history: historyFor(db, patientId),
      questions: [
        for (final q in db.questions)
          if (q.patientId == patientId) q,
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      declines: activeDeclines(db, patientId),
    );
  }

  ReconRow resolveFlag(int reconId, String note) {
    requireRole(Roles.clinicianRoles);
    final recon = db.recons.where((r) => r.id == reconId).firstOrNull;
    final scan = recon == null
        ? null
        : db.scans.where((s) => s.id == recon.scanId).firstOrNull;
    if (scan == null) throw AccessDeniedException(message: 'Not found.');
    requireLink(patientId: scan.patientId, roles: _clinicalCareRoles);
    return upsert(
      db.recons,
      recon!.copyWith(resolvedNote: note.trim(), resolvedBy: uid),
      (r) => r.id,
    );
  }

  // alerts ----------------------------------------------------------------

  List<Alert> alertsList(int? patientId) {
    final p = requireLink(patientId: patientId, roles: _anyCareRole);
    return [
      for (final a in db.alerts)
        if (a.patientId == p.id) a,
    ]..sort((a, b) => b.sentAt.compareTo(a.sentAt));
  }

  Alert alertsAck(int alertId) {
    final alert = db.alerts.where((a) => a.id == alertId).firstOrNull;
    if (alert == null) throw AccessDeniedException(message: 'Not found.');
    requireLink(patientId: alert.patientId, roles: _anyCareRole);
    return upsert(db.alerts, alert.copyWith(ackAt: _now()), (a) => a.id);
  }
}

// Shared helpers (ports of PlanRepository / ScanService / historyFor) -----

/// Items of plan [planId] in source order.
List<PlanItemRow> itemsOf(DemoDb db, int planId) => [
  for (final i in db.items)
    if (i.planId == planId) i,
]..sort((a, b) => a.id!.compareTo(b.id!));

/// The patient's newest plan with its items, or `null`.
PlanView? latestPlan(DemoDb db, int patientId) {
  final plans = [
    for (final p in db.plans)
      if (p.patientId == patientId) p,
  ];
  if (plans.isEmpty) return null;
  final plan = plans.reduce((a, b) => a.id! > b.id! ? a : b);
  return PlanView(plan: plan, items: itemsOf(db, plan.id!));
}

/// Standing F12 declines for [patientId], newest first (port of
/// `DeclineService.active`).
List<MedDecline> activeDeclines(DemoDb db, int patientId) => [
  for (final d in db.declines)
    if (d.patientId == patientId && d.undoneAt == null && d.closedAt == null) d,
]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

/// Rebuilds dose schedules from the plan (port of
/// `PlanRepository.syncSchedules`): Stop / Hold suspend reminders at once,
/// and a declined item (F12) stays inactive.
void syncSchedules(DemoDb db, PlanView view) {
  final corePlan = planToCore(view.plan, view.items);
  final reminders = {
    for (final r in core.reminderItems(corePlan)) r.itemId: r.slots,
  };
  final declined = {
    for (final d in db.declines)
      if (d.undoneAt == null && d.closedAt == null) d.planItemId,
  };
  for (final row in view.items) {
    final slots = reminders[row.itemKey];
    final sig = planItemToCore(row).sig;
    final existing = db.schedules
        .where((s) => s.planItemId == row.id)
        .firstOrNull;
    upsert(
      db.schedules,
      DoseSchedule(
        id: existing?.id ?? db.newId(),
        planItemId: row.id!,
        slotsJson: encodeOrdered([
          for (final s in slots ?? const <core.DoseSlot>[]) s.name,
        ]),
        prn: sig?.prn ?? false,
        active: slots != null && !declined.contains(row.id),
        suspendedUntil: row.action == 'hold' ? row.holdUntil : null,
      ),
      (s) => s.id,
    );
  }
}

/// Scan history, newest first (port of `ScanEndpoint.historyFor`).
List<ScanHistoryEntry> historyFor(DemoDb db, int patientId) {
  final scans = [
    for (final s in db.scans)
      if (s.patientId == patientId) s,
  ]..sort((a, b) => b.id!.compareTo(a.id!));
  final byScan = {for (final r in db.recons) r.scanId: r};
  return [
    for (final s in scans)
      if (byScan[s.id] != null) ScanHistoryEntry(scan: s, recon: byScan[s.id]!),
  ];
}

/// Reconciles and stores one confirmed scan (port of `ScanService.submit`):
/// the same `reconcileWithSafety` and shipped rule set as the server.
ReconOutcome submitScanFor(DemoDb db, Patient patient, ScanInput input) {
  final view = latestPlan(db, patient.id!);
  final plan = view == null || view.plan.status == PlanStatus.draft
      ? const core.Plan(id: 'none', items: [])
      : planToCore(view.plan, view.items);
  final scan = scanToCore(input);
  final result = core.reconcileWithSafety(
    plan,
    scan,
    core.ShippedRules.ruleSet,
  );
  final stored = BottleScan(
    id: db.newId(),
    patientId: patient.id!,
    ndc11: input.ndc11,
    rxcui: input.rxcui,
    name: input.name,
    ingsJson: encodeList(scan.ings),
    strength: scan.strength?.display ?? '',
    form: input.form,
    sigRaw: input.sigRaw,
    sigJson: scan.sig == null ? null : jsonEncode(scan.sig!.toJson()),
    ocrText: input.ocrText,
    conf: input.conf,
    confirmed: input.confirmed,
    classIdsJson: encodeList(input.classIds),
  );
  db.scans.add(stored);
  final itemRow = result.itemId == null || view == null
      ? null
      : view.items.where((r) => r.itemKey == result.itemId).firstOrNull;
  final recon = ReconRow(
    id: db.newId(),
    scanId: stored.id!,
    planItemId: itemRow?.id,
    itemKey: result.itemId,
    status: result.status.name,
    reason: result.reason,
    sev: result.sev.name,
    flagsJson: jsonEncode([
      for (final f in result.flags) {'code': f.code, 'sev': f.sev.name},
    ]),
    paramsJson: jsonEncode(result.params),
    ruleVersion: result.ruleVersion,
  );
  db.recons.add(recon);
  Question? question;
  if (result.createsQuestion) {
    question = Question(
      id: db.newId(),
      patientId: patient.id!,
      text: autoQuestionText(result, input.name),
      source: 'auto',
      linkedReconId: recon.id,
    );
    db.questions.add(question);
  }
  if (result.createsFlag) {
    raiseAlert(
      db,
      patient,
      type: 'red_result',
      sev: result.sev.name,
      dedupeKey: 'red:${recon.id}',
    );
  }
  return ReconOutcome(
    reconId: recon.id!,
    scanId: stored.id!,
    status: result.status.name,
    reason: result.reason,
    sev: result.sev.name,
    itemKey: result.itemId,
    flags: flagsToDto(result.flags),
    ruleVersion: result.ruleVersion,
    params: result.params,
    questionId: question?.id,
    needsAcknowledgment: result.needsAcknowledgment,
  );
}

/// Logs a caregiver alert once per [dedupeKey] (port of
/// `AlertService.raise`; the browser demo sends no push).
void raiseAlert(
  DemoDb db,
  Patient patient, {
  required String type,
  required String sev,
  required String dedupeKey,
}) {
  if (db.alerts.any((a) => a.dedupeKey == dedupeKey)) return;
  final recipients = [
    for (final l in db.links)
      if (l.patientId == patient.id &&
          l.role == CareRole.caregiver &&
          l.status == LinkStatus.active &&
          l.userId != null)
        l.userId!.uuid,
  ];
  db.alerts.add(
    Alert(
      id: db.newId(),
      patientId: patient.id!,
      type: type,
      sev: sev,
      dedupeKey: dedupeKey,
      recipientsJson: jsonEncode(recipients),
    ),
  );
}
