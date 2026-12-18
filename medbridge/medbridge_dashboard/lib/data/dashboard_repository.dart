import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

/// One question with the patient it belongs to (for the inbox).
class InboxQuestion {
  const InboxQuestion({required this.question, required this.patientName});
  final Question question;
  final String patientName;
}

/// Everything the dashboard reads and writes. The single write path:
/// screens never call the client directly. Faked in tests.
abstract interface class DashboardRepository {
  /// Fires when someone signs in or out.
  Listenable get authChanges;
  bool get isSignedIn;
  Future<MeView> me();
  Future<List<PatientSummary>> patients();
  Future<List<FlaggedScan>> flagged();
  Future<PcpSummary> summary(int patientId);
  Future<List<InboxQuestion>> inbox();
  Future<void> verifyPlan(int planId);
  Future<void> editItem(int itemId, PlanItemInput input);
  Future<void> resolveFlag(int reconId, String note);
  Future<void> answer(int questionId, String text);

  /// F12: respond to a patient's "I don't plan to take this".
  Future<void> respondDecline(int declineId, String response, {String? note});
  Future<void> signOut();
}

/// The real repository over the Serverpod client. Every call is
/// role-checked, link-scoped and audit-logged on the server (A10).
class ServerDashboardRepository implements DashboardRepository {
  ServerDashboardRepository(this._client);
  final Client _client;

  @override
  Listenable get authChanges => _client.auth.authInfoListenable;

  @override
  bool get isSignedIn => _client.auth.isAuthenticated;

  @override
  Future<MeView> me() => _client.patient.me();

  @override
  Future<List<PatientSummary>> patients() => _client.dashboard.patients();

  @override
  Future<List<FlaggedScan>> flagged() => _client.dashboard.flagged();

  @override
  Future<PcpSummary> summary(int patientId) =>
      _client.dashboard.summary(patientId);

  @override
  Future<List<InboxQuestion>> inbox() async {
    final out = <InboxQuestion>[];
    for (final p in await patients()) {
      final qs = await _client.questions.list(patientId: p.patientId);
      out.addAll([
        for (final q in qs)
          InboxQuestion(question: q, patientName: p.firstName),
      ]);
    }
    // Open first, then newest first.
    return out..sort((a, b) {
      final open = a.question.status.index.compareTo(b.question.status.index);
      return open != 0
          ? open
          : b.question.createdAt.compareTo(a.question.createdAt);
    });
  }

  @override
  Future<void> verifyPlan(int planId) => _client.plan.verify(planId);

  @override
  Future<void> editItem(int itemId, PlanItemInput input) =>
      _client.plan.editItem(itemId, input);

  @override
  Future<void> resolveFlag(int reconId, String note) =>
      _client.dashboard.resolveFlag(reconId, note);

  @override
  Future<void> answer(int questionId, String text) =>
      _client.questions.answer(questionId, text);

  @override
  Future<void> respondDecline(
    int declineId,
    String response, {
    String? note,
  }) => _client.dashboard.respondDecline(declineId, response, note: note);

  @override
  Future<void> signOut() => _client.auth.signOutDevice();
}

/// Overridden in `bootstrap()` (real) and in tests (fake).
final repositoryProvider = Provider<DashboardRepository>(
  (ref) => throw StateError('repositoryProvider must be overridden'),
);
