import 'package:serverpod/serverpod.dart';

import '../core/access.dart';
import '../generated/protocol.dart';
import '../services/decline_service.dart';
import '../services/plan_repository.dart';

/// Daily schedule and adherence log (A10 `schedule`, F5).
class ScheduleEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Schedules for the newest plan, each with its last 48 h of dose events.
  Future<List<ScheduleView>> get(Session session, {int? patientId}) async {
    final patient = await requireLink(
      session,
      patientId: patientId,
      roles: anyCareRole,
    );
    await audit(session, 'read', 'schedule', patient.id!);
    final view = await PlanRepository.latest(session, patient.id!);
    if (view == null || view.items.isEmpty) return [];
    final byId = {for (final i in view.items) i.id!: i};
    final schedules = await DoseSchedule.db.find(
      session,
      where: (t) => t.planItemId.inSet(byId.keys.toSet()),
      orderBy: (t) => t.planItemId,
    );
    final since = DateTime.now().toUtc().subtract(const Duration(hours: 48));
    return [
      for (final s in schedules)
        ScheduleView(
          schedule: s,
          item: byId[s.planItemId]!,
          events: await DoseEvent.db.find(
            session,
            where: (t) => t.scheduleId.equals(s.id!) & (t.dueAt > since),
            orderBy: (t) => t.dueAt,
          ),
        ),
    ];
  }

  /// Logs Taken / Skip for one due dose (upsert by schedule + due time).
  Future<DoseEvent> logDose(
    Session session,
    int scheduleId,
    DateTime dueAt,
    DoseState state,
  ) async {
    final patient = await requireLink(session);
    final schedule = await DoseSchedule.db.findById(session, scheduleId);
    final item = schedule == null
        ? null
        : await PlanItemRow.db.findById(session, schedule.planItemId);
    final plan = item == null
        ? null
        : await DischargePlan.db.findById(session, item.planId);
    if (plan == null || plan.patientId != patient.id) {
      throw AccessDeniedException(message: 'Not your schedule.');
    }
    final due = dueAt.toUtc();
    final existing = await DoseEvent.db.findFirstRow(
      session,
      where: (t) => t.scheduleId.equals(scheduleId) & t.dueAt.equals(due),
    );
    final event = DoseEvent(
      id: existing?.id,
      scheduleId: scheduleId,
      dueAt: due,
      state: state,
      loggedAt: DateTime.now().toUtc(),
    );
    await audit(session, 'write', 'dose_event', scheduleId);
    return existing == null
        ? DoseEvent.db.insertRow(session, event)
        : DoseEvent.db.updateRow(session, event);
  }

  /// F12: the patient says they don't plan to take [planItemId]. The plan is
  /// unchanged; the care team gets a Question and caregivers an alert, and
  /// the item's reminders stop. Patient only.
  Future<MedDecline> decline(
    Session session,
    int planItemId,
    String reason, {
    String? note,
  }) async {
    final patient = await requireLink(session);
    return DeclineService.decline(
      session,
      patient,
      planItemId,
      reason,
      note: note,
    );
  }

  /// F12: "I'll take it again". Reminders resume. Patient only.
  Future<MedDecline> undoDecline(Session session, int declineId) async {
    final patient = await requireLink(session);
    return DeclineService.undo(session, patient, declineId);
  }

  /// Standing declines for the caller or a linked patient.
  Future<List<MedDecline>> declines(Session session, {int? patientId}) async {
    final patient = await requireLink(
      session,
      patientId: patientId,
      roles: anyCareRole,
    );
    await audit(session, 'read', 'med_decline', patient.id!);
    return DeclineService.active(session, patient.id!);
  }
}
