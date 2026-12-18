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

  /// Care-team responses (dashboard), as stored.
  static const responses = {'keep_taking', 'agree_stop', 'contacted'};

  /// Longest note kept.
  static const maxNote = 500;

  /// Standing declines for [patientId] (not undone by the patient, not
  /// closed by "Agree to stop"), newest first.
  static Future<List<MedDecline>> active(Session session, int patientId) =>
      MedDecline.db.find(
        session,
        where: (t) =>
            t.patientId.equals(patientId) &
            t.undoneAt.equals(null) &
            t.closedAt.equals(null),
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
      where: (t) =>
          t.planItemId.inSet(itemIds) &
          t.undoneAt.equals(null) &
          t.closedAt.equals(null),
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
      where: (t) =>
          t.planItemId.equals(planItemId) &
          t.undoneAt.equals(null) &
          t.closedAt.equals(null),
    );
    if (standing != null) return standing;
    final cleanNote = _clean(note);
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
    if (row.undoneAt != null || row.closedAt != null) return row;
    final updated = await MedDecline.db.updateRow(
      session,
      row.copyWith(undoneAt: DateTime.now().toUtc()),
    );
    final view = await PlanRepository.latest(session, patient.id!);
    if (view != null) await PlanRepository.syncSchedules(session, view);
    await audit(session, 'write', 'med_decline.undo', declineId);
    return updated;
  }

  /// A clinician responds to a standing decline (dashboard). The latest
  /// response wins; the linked Question is answered with it.
  ///
  /// - `keep_taking`: asks the patient to keep taking it (note required).
  ///   Only the patient can undo their decline.
  /// - `agree_stop`: pharmacist only. The item becomes Stopped on the plan
  ///   and the decline is closed.
  /// - `contacted`: marks it handled; the decline stays.
  static Future<MedDecline> respond(
    Session session,
    int declineId,
    String response, {
    String? note,
  }) async {
    await requireRole(session, Roles.clinicianRoles);
    final row = await MedDecline.db.findById(session, declineId);
    if (row == null) throw AccessDeniedException(message: 'Not found.');
    await requireLink(
      session,
      patientId: row.patientId,
      roles: clinicalCareRoles,
    );
    if (!responses.contains(response)) {
      throw AccessDeniedException(message: 'Choose a response.');
    }
    if (row.undoneAt != null || row.closedAt != null) {
      throw AccessDeniedException(message: 'This is no longer open.');
    }
    final cleanNote = _clean(note);
    if (response == 'keep_taking' && cleanNote == null) {
      throw AccessDeniedException(
        message: 'Say why they should keep taking it.',
      );
    }
    if (response == 'agree_stop') {
      await requireRole(session, {Roles.pharmacist});
    }
    final now = DateTime.now().toUtc();
    final uid = callerId(session);
    final updated = await session.db.transaction((tx) async {
      if (response == 'agree_stop') {
        final item = await PlanItemRow.db.findById(
          session,
          row.planItemId,
          transaction: tx,
        );
        if (item == null) throw AccessDeniedException(message: 'Not found.');
        await PlanItemRow.db.updateRow(
          session,
          item.copyWith(action: 'stop'),
          transaction: tx,
        );
      }
      final q = row.questionId == null
          ? null
          : await Question.db.findById(
              session,
              row.questionId!,
              transaction: tx,
            );
      if (q != null) {
        await Question.db.updateRow(
          session,
          q.copyWith(
            status: QuestionStatus.answered,
            answer: answerText(response, cleanNote),
            answeredBy: uid,
            answeredAt: now,
          ),
          transaction: tx,
        );
      }
      return MedDecline.db.updateRow(
        session,
        row.copyWith(
          response: response,
          responseNote: cleanNote,
          respondedBy: uid,
          respondedAt: now,
          closedAt: response == 'agree_stop' ? now : null,
        ),
        transaction: tx,
      );
    });
    if (response == 'agree_stop') {
      final view = await PlanRepository.latest(session, row.patientId);
      if (view != null) await PlanRepository.syncSchedules(session, view);
    }
    await audit(session, 'write', 'med_decline.respond', declineId);
    return updated;
  }

  /// The care team's answer to the linked Question. Mirrored by the demo.
  static String answerText(String response, String? note) {
    final extra = note == null ? '' : ' $note';
    return switch (response) {
      'keep_taking' => note ?? '',
      'agree_stop' =>
        'Your care team agreed you can stop this medicine. '
            'It is now marked Stopped on your plan.$extra',
      _ => 'Your care team has seen this.$extra',
    };
  }

  static String? _clean(String? note) {
    final trimmed = note?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.substring(0, trimmed.length.clamp(0, maxNote));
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
