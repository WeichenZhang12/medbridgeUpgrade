import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbridge_client/medbridge_client.dart';

import 'dashboard_repository.dart';

/// Clinical roles that may use the dashboard.
const clinicianRoles = {'pharmacist', 'clinician', 'pcp'};

/// Who is signed in.
final meProvider = FutureProvider<MeView>(
  (ref) => ref.read(repositoryProvider).me(),
);

/// Whether the signed-in user is a pharmacist (may verify and edit).
final isPharmacistProvider = Provider<bool>(
  (ref) => ref.watch(meProvider).value?.roles.contains('pharmacist') ?? false,
);

/// Linked patients, red-first (sorted by the server).
final patientsProvider = FutureProvider<List<PatientSummary>>(
  (ref) => ref.read(repositoryProvider).patients(),
);

/// Red and amber results across linked patients.
final flaggedProvider = FutureProvider<List<FlaggedScan>>(
  (ref) => ref.read(repositoryProvider).flagged(),
);

/// Questions across linked patients, open first.
final inboxProvider = FutureProvider<List<InboxQuestion>>(
  (ref) => ref.read(repositoryProvider).inbox(),
);

/// Full read-only picture of one patient (plan, scans, questions).
final summaryProvider = FutureProvider.family<PcpSummary, int>(
  (ref, patientId) => ref.read(repositoryProvider).summary(patientId),
);

/// Search text on the patient list.
class PatientQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String q) => state = q;
}

final patientQueryProvider = NotifierProvider<PatientQueryNotifier, String>(
  PatientQueryNotifier.new,
);

/// The patient list filtered by the search text (derived, never stored).
final visiblePatientsProvider = Provider<AsyncValue<List<PatientSummary>>>((
  ref,
) {
  final q = ref.watch(patientQueryProvider).trim().toLowerCase();
  return ref
      .watch(patientsProvider)
      .whenData(
        (all) => q.isEmpty
            ? all
            : [
                for (final p in all)
                  if (p.firstName.toLowerCase().contains(q)) p,
              ],
      );
});

/// Writes: each goes through the repository, then refreshes what it changed.
class DashboardActions {
  DashboardActions(this._ref);
  final Ref _ref;

  DashboardRepository get _repo => _ref.read(repositoryProvider);

  void _refresh({int? patientId}) {
    _ref
      ..invalidate(patientsProvider)
      ..invalidate(flaggedProvider)
      ..invalidate(inboxProvider);
    if (patientId != null) _ref.invalidate(summaryProvider(patientId));
  }

  Future<void> verifyPlan(int patientId, int planId) async {
    await _repo.verifyPlan(planId);
    _refresh(patientId: patientId);
  }

  Future<void> editItem(int patientId, int itemId, PlanItemInput input) async {
    await _repo.editItem(itemId, input);
    _refresh(patientId: patientId);
  }

  Future<void> resolveFlag(int patientId, int reconId, String note) async {
    await _repo.resolveFlag(reconId, note);
    _refresh(patientId: patientId);
  }

  Future<void> answer(int patientId, int questionId, String text) async {
    await _repo.answer(questionId, text);
    _refresh(patientId: patientId);
  }

  /// F12: `keep_taking`, `agree_stop` (pharmacist) or `contacted`.
  Future<void> respondDecline(
    int patientId,
    int declineId,
    String response, {
    String? note,
  }) async {
    await _repo.respondDecline(declineId, response, note: note);
    _refresh(patientId: patientId);
  }
}

final actionsProvider = Provider<DashboardActions>(DashboardActions.new);
