import 'package:flutter/foundation.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:medbridge_dashboard/data/dashboard_repository.dart';

/// Synthetic B10 patient "R. Doe, 78" as the dashboard sees it.
abstract final class B10 {
  static const patientId = 1;
  static const planId = 10;

  static final patient = Patient(
    id: patientId,
    userId: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
    firstName: 'R. Doe',
    birthYear: 1948,
  );

  static PlanItemRow item(
    int id,
    String action,
    String name,
    String strength,
    String sig, [
    String classIdsJson = '[]',
  ]) => PlanItemRow(
    id: id,
    planId: planId,
    itemKey: 'i$id',
    action: action,
    name: name,
    scd: '${name.toUpperCase()} SCD',
    ingsJson: '["${name.split(' ').first}"]',
    strength: strength,
    form: 'tablet',
    sigRaw: sig,
    src: '$name $strength tablet  $sig',
    conf: 0.95,
    classIdsJson: classIdsJson,
  );

  static final items = [
    item(1, 'start', 'losartan', '50 mg', 'Take 1 tab PO daily', '["C09CA"]'),
    item(2, 'stop', 'lisinopril', '10 mg', '', '["C09AA"]'),
    item(
      3,
      'change',
      'metoprolol succinate ER',
      '25 mg',
      'Take 1 tab PO daily',
      '["C07AB","C07FB"]',
    ),
    item(
      4,
      'keep',
      'atorvastatin',
      '40 mg',
      'Take 1 tab PO QHS',
      '["C10AA","C10BX"]',
    ),
    item(5, 'hold', 'metformin', '500 mg', 'Take 1 tab PO BID', '["A10BA"]'),
  ];

  static ScanHistoryEntry scan(
    int id,
    String name,
    String status,
    String sev,
    String reason,
  ) => ScanHistoryEntry(
    scan: BottleScan(
      id: id,
      patientId: patientId,
      name: name,
      ingsJson: '[]',
      strength: '',
      form: 'tablet',
      sigRaw: '',
      ocrText: '',
      conf: 0.95,
      confirmed: true,
    ),
    recon: ReconRow(
      id: 100 + id,
      scanId: id,
      status: status,
      reason: reason,
      sev: sev,
      ruleVersion: 'test',
    ),
  );

  static final history = [
    scan(1, 'lisinopril 10 mg', 'stop', 'red', 'PLAN_STOP'),
    scan(
      2,
      'metoprolol succinate ER 50 mg',
      'changed',
      'red',
      'OLD_STRENGTH_BOTTLE',
    ),
    scan(3, 'benazepril 20 mg', 'duplicate', 'red', 'SAME_CLASS_AS:i1'),
    scan(4, 'omeprazole 20 mg', 'unknown', 'amber', 'NOT_ON_PLAN'),
    scan(5, 'atorvastatin 40 mg', 'keep', 'ok', 'MATCH'),
  ];

  static Question question(int id, String text, {String? answer}) => Question(
    id: id,
    patientId: patientId,
    text: text,
    source: 'auto',
    status: answer == null ? QuestionStatus.open : QuestionStatus.answered,
    answer: answer,
  );
}

/// In-memory repository: records writes and applies them to its data.
class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({this.roles = const ['pharmacist']});

  final List<String> roles;

  /// When true, me() fails like a server error.
  bool failMe = false;
  final auth = ValueNotifier<bool>(true);
  PlanStatus planStatus = PlanStatus.unverified;
  final List<PlanItemRow> items = [...B10.items];
  final List<Question> questions = [
    B10.question(1, 'Stopped lisinopril: what should I do with it?'),
    B10.question(2, 'Old metoprolol strength bottle'),
    B10.question(3, 'Benazepril may do the same job as losartan'),
    B10.question(4, 'Omeprazole is not on my plan'),
  ];
  final Map<int, String> resolved = {};
  final List<(int, PlanItemInput)> edits = [];

  /// Standing F12 declines ("I don't plan to take this").
  final List<MedDecline> declines = [];

  /// F12 care-team responses sent: (declineId, response, note).
  final List<(int, String, String?)> responses = [];

  @override
  Future<void> respondDecline(
    int declineId,
    String response, {
    String? note,
  }) async {
    responses.add((declineId, response, note));
    final i = declines.indexWhere((d) => d.id == declineId);
    final updated = declines[i].copyWith(
      response: response,
      responseNote: note,
      closedAt: response == 'agree_stop' ? DateTime.utc(2026, 12, 18) : null,
    );
    if (response == 'agree_stop') {
      declines.removeAt(i);
    } else {
      declines[i] = updated;
    }
  }

  @override
  Listenable get authChanges => auth;

  @override
  bool get isSignedIn => auth.value;

  @override
  Future<MeView> me() async => failMe
      ? throw Exception('500')
      : MeView(roles: roles, linkedPatients: [B10.patient]);

  @override
  Future<List<PatientSummary>> patients() async => [
    PatientSummary(
      patientId: B10.patientId,
      firstName: 'R. Doe',
      birthYear: 1948,
      planId: B10.planId,
      planStatus: planStatus.name,
      redCount: B10.history
          .where(
            (e) => e.recon.sev == 'red' && !resolved.containsKey(e.recon.id),
          )
          .length,
      amberCount: 1,
      openQuestions: questions
          .where((q) => q.status == QuestionStatus.open)
          .length,
      declinedCount: declines.where((d) => d.response == null).length,
    ),
    PatientSummary(
      patientId: 2,
      firstName: 'J. Smith',
      birthYear: 1955,
      redCount: 0,
      amberCount: 0,
      openQuestions: 0,
    ),
  ];

  @override
  Future<List<FlaggedScan>> flagged() async => [
    for (final e in B10.history)
      if (e.recon.sev == 'red' || e.recon.sev == 'amber')
        FlaggedScan(
          reconId: e.recon.id!,
          patientId: B10.patientId,
          patientName: 'R. Doe',
          scanName: e.scan.name,
          status: e.recon.status,
          reason: e.recon.reason,
          sev: e.recon.sev,
          createdAt: DateTime.utc(2026, 11, 16),
          resolvedNote: resolved[e.recon.id],
        ),
  ];

  @override
  Future<PcpSummary> summary(int patientId) async => PcpSummary(
    patient: B10.patient,
    plan: PlanView(
      plan: DischargePlan(
        id: B10.planId,
        patientId: B10.patientId,
        status: planStatus,
        allergiesJson: '["penicillin"]',
        unrecognizedJson: '["Follow up with Dr. Lee in 1 week"]',
      ),
      items: items,
    ),
    history: B10.history,
    questions: questions,
    declines: declines,
  );

  @override
  Future<List<InboxQuestion>> inbox() async => [
    for (final q in questions)
      InboxQuestion(question: q, patientName: 'R. Doe'),
  ];

  @override
  Future<void> verifyPlan(int planId) async => planStatus = PlanStatus.verified;

  @override
  Future<void> editItem(int itemId, PlanItemInput input) async =>
      edits.add((itemId, input));

  @override
  Future<void> resolveFlag(int reconId, String note) async =>
      resolved[reconId] = note;

  @override
  Future<void> answer(int questionId, String text) async {
    final i = questions.indexWhere((q) => q.id == questionId);
    questions[i] = questions[i].copyWith(
      status: QuestionStatus.answered,
      answer: text,
    );
  }

  @override
  Future<void> signOut() async => auth.value = false;
}
