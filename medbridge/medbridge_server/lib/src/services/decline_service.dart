import 'package:serverpod/serverpod.dart';

import '../core/access.dart';
import '../generated/protocol.dart';
import 'alert_service.dart';
import 'plan_repository.dart';

/// F12: the patient's own "I don't plan to take this". Never changes the
/// plan; it tells the care team (Question + caregiver alert) and turns the
/// item's reminders and missed-dose alerts off while it stands.
abstract final class DeclineService {
  /// Reasons the app offers, as stored.
  static const reasons = {'side_effects', 'cost', 'not_needed', 'other'};

  /// Plan actions a patient can decline: the ones they are meant to take.
  static const declinableActions = {'keep', 'change', 'start'};

  /// Longest note kept.
  static const maxNote = 500;

  /// Standing declines for [patientId], newest first.
  static Future<List<MedDecline>> active(Session session, int patientId) =>
      MedDecline.db.find(
        session,
        where: (t) => t.patientId.equals(patientId) & t.undoneAt.equals(null),
        orderBy: (t) => t.createdAt.desc(),
      );

  /// Ids of the plan items in [itemIds] that have a standing decline.
  static Future<Set<int>> declinedItemIds(
    Session session,
    Set<int> itemIds,
  ) async {
    if (itemIds.isEmpty) return const {};
    final rows = await MedDecline.db.find(
      session,
      where: (t) => t.planItemId.inSet(itemIds) & t.undoneAt.equals(null),
    );
    return {for (final r in rows) r.planItemId};
  }

  /// Records a decline for [planItemId] of [patient]'s current plan.
  /// Idempotent: a standing decline for the item is returned unchanged.
  static Future<MedDecline> decline(
    Session session,
    Patient patient,
    int planItemId,
    String reason, {
    String? note,
  }) async {
    if (!reasons.contains(reason)) {
      throw AccessDeniedException(message: 'Choose a reason.');
    }
    final view = await PlanRepository.latest(session, patient.id!);
    final item = view?.items.where((i) => i.id == planItemId).firstOrNull;
    if (view == null || item == null) {
      throw AccessDeniedException(message: 'Not on your current plan.');
    }
    if (view.plan.status == PlanStatus.draft) {
      throw AccessDeniedException(message: 'Confirm your plan first.');
    }
    if (!declinableActions.contains(item.action)) {
      throw AccessDeniedException(
        message: 'This medicine is already stopped or paused.',
      );
    }
    final standing = await MedDecline.db.findFirstRow(
      session,
      where: (t) => t.planItemId.equals(planItemId) & t.undoneAt.equals(null),
    );
    if (standing != null) return standing;
    final trimmed = note?.trim();
    final cleanNote = trimmed == null || trimmed.isEmpty
        ? null
        : trimmed.substring(0, trimmed.length.clamp(0, maxNote));
    final saved = await session.db.transaction((tx) async {
      final question = await Question.db.insertRow(
        session,
        Question(
          patientId: patient.id!,
          text: questionText(item.name, reason, cleanNote),
          source: 'auto',
        ),
        transaction: tx,
      );
      final row = await MedDecline.db.insertRow(
        session,
        MedDecline(
          patientId: patient.id!,
          planItemId: planItemId,
          reason: reason,
          note: cleanNote,
          questionId: question.id,
        ),
        transaction: tx,
      );
      await AlertService.raise(
        session,
        patient,
        type: 'med_declined',
        sev: 'amber',
        dedupeKey: 'declined:${row.id}',
        transaction: tx,
      );
      return row;
    });
    await PlanRepository.syncSchedules(session, view);
    await audit(session, 'write', 'med_decline', saved.id!);
    return saved;
  }

  /// The patient takes it back ("I'll take it again"): reminders resume.
  /// The Question stays so the care team keeps the history.
  static Future<MedDecline> undo(
    Session session,
    Patient patient,
    int declineId,
  ) async {
    final row = await MedDecline.db.findById(session, declineId);
    if (row == null || row.patientId != patient.id) {
      throw AccessDeniedException(message: 'Not found.');
    }
    if (row.undoneAt != null) return row;
    final updated = await MedDecline.db.updateRow(
      session,
      row.copyWith(undoneAt: DateTime.now().toUtc()),
    );
    final view = await PlanRepository.latest(session, patient.id!);
    if (view != null) await PlanRepository.syncSchedules(session, view);
    await audit(session, 'write', 'med_decline.undo', declineId);
    return updated;
  }

  /// The auto Question, in the patient's voice. Mirrored by the demo server.
  static String questionText(String medName, String reason, String? note) {
    final why = switch (reason) {
      'side_effects' => 'because of side effects',
      'cost' => 'because of the cost',
      'not_needed' => "because I don't think I need it",
      _ => 'for another reason',
    };
    final extra = note == null ? '' : ' ($note)';
    return 'I don\'t plan to take "$medName" $why$extra. '
        'What should I do?';
  }
}
