import 'package:medbridge_server/src/core/adapters.dart';
import 'package:medbridge_server/src/generated/protocol.dart';
import 'package:medbridge_server/src/services/dose_monitor.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/scenario.dart';
import 'test_tools/serverpod_test_tools.dart';

/// F12: "I don't plan to take this". The plan never changes; the care team
/// is told and the item's reminders stop while the decline stands.
void main() {
  withServerpod(
    'Given R. Doe declines atorvastatin (F12)',
    (sb, endpoints) {
      final session = sb.build();
      late UuidValue caregiverId;
      late TestSessionBuilder patient, caregiver, pharmacist;
      late PlanView plan;
      late PlanItemRow atorva;
      late MedDecline decline;

      Future<DoseSchedule> scheduleOf(PlanItemRow item) async =>
          (await DoseSchedule.db.findFirstRow(
            session,
            where: (t) => t.planItemId.equals(item.id!),
          ))!;

      setUpAll(() async {
        final patientId = await createUser(session, {});
        caregiverId = await createUser(session, {});
        final pharmacistId = await createUser(session, {'pharmacist'});
        patient = as(sb, patientId);
        caregiver = as(sb, caregiverId);
        pharmacist = as(sb, pharmacistId);
        await endpoints.patient.register(patient, 'patient', 'R.', 'en', -360);
        await endpoints.patient.register(
          caregiver,
          'caregiver',
          'Sam',
          'en',
          -360,
        );
        final draft = await endpoints.plan.uploadDraft(
          patient,
          toInput(rDoeDraft()),
        );
        plan = await endpoints.plan.confirm(patient, draft.plan.id!);
        final cg = await endpoints.care.createInvite(
          patient,
          CareRole.caregiver,
        );
        await endpoints.care.acceptInvite(caregiver, cg.inviteCode);
        final ph = await endpoints.care.createInvite(
          patient,
          CareRole.pharmacist,
        );
        await endpoints.care.acceptInvite(pharmacist, ph.inviteCode);
        atorva = plan.items.firstWhere((i) => i.itemKey == 'atorvastatin');
        expect((await scheduleOf(atorva)).active, isTrue);

        decline = await endpoints.schedule.decline(
          patient,
          atorva.id!,
          'side_effects',
          note: '  muscle aches  ',
        );
      });

      test('then the decline is stored with its reason and trimmed note', () {
        expect(decline.planItemId, atorva.id);
        expect(decline.reason, 'side_effects');
        expect(decline.note, 'muscle aches');
        expect(decline.undoneAt, isNull);
        expect(decline.questionId, isNotNull);
      });

      test('then the plan itself is unchanged', () async {
        final now = await endpoints.plan.get(patient);
        final row = now!.items.firstWhere((i) => i.id == atorva.id);
        expect(row.action, 'keep');
        expect(row.name, atorva.name);
        expect(now.plan.id, plan.plan.id);
      });

      test('then an auto Question asks the care team', () async {
        final qs = await endpoints.questions.list(patient);
        final q = qs.firstWhere((q) => q.id == decline.questionId);
        expect(q.source, 'auto');
        expect(q.text, contains('atorvastatin'));
        expect(q.text, contains('side effects'));
        expect(q.text, contains('muscle aches'));
      });

      test('then the caregiver is alerted, with no drug name', () async {
        final alerts = await endpoints.alerts.list(
          caregiver,
          patientId: plan.plan.patientId,
        );
        final a = alerts.singleWhere((a) => a.type == 'med_declined');
        expect(a.sev, 'amber');
        expect(a.recipientsJson, contains(caregiverId.toString()));
        expect(a.toJson().toString(), isNot(contains('atorvastatin')));
      });

      test('then its reminders are off; the others are untouched', () async {
        final s = await endpoints.schedule.get(patient);
        final active = [
          for (final v in s)
            if (v.schedule.active) v.item.itemKey,
        ];
        expect(active, ['losartan', 'metoprolol']);
      });

      test('then declining again returns the same decline', () async {
        final again = await endpoints.schedule.decline(
          patient,
          atorva.id!,
          'cost',
        );
        expect(again.id, decline.id);
        expect(again.reason, 'side_effects');
      });

      test('then the patient, caregiver and pharmacist all see it', () async {
        for (final (user, id) in [
          (patient, null),
          (caregiver, plan.plan.patientId),
          (pharmacist, plan.plan.patientId),
        ]) {
          final list = await endpoints.schedule.declines(user, patientId: id);
          expect(list.map((d) => d.id), [decline.id]);
        }
      });

      test('then only the patient can decline', () async {
        for (final user in [caregiver, pharmacist]) {
          await expectLater(
            endpoints.schedule.decline(user, atorva.id!, 'cost'),
            throwsA(isA<AccessDeniedException>()),
          );
        }
      });

      test('then stopped items and unknown reasons are refused', () async {
        final lisinopril = plan.items.firstWhere(
          (i) => i.itemKey == 'lisinopril',
        );
        await expectLater(
          endpoints.schedule.decline(patient, lisinopril.id!, 'cost'),
          throwsA(isA<AccessDeniedException>()),
        );
        final losartan = plan.items.firstWhere((i) => i.itemKey == 'losartan');
        await expectLater(
          endpoints.schedule.decline(patient, losartan.id!, 'because'),
          throwsA(isA<AccessDeniedException>()),
        );
      });

      test('then the dashboard shows it on the list and the plan', () async {
        final pts = await endpoints.dashboard.patients(pharmacist);
        expect(pts.single.declinedCount, 1);
        final summary = await endpoints.dashboard.summary(
          pharmacist,
          plan.plan.patientId,
        );
        expect(summary.declines.map((d) => d.planItemId), [atorva.id]);
      });

      test('then a pharmacist edit does not restart its reminders', () async {
        await endpoints.plan.editItem(
          pharmacist,
          atorva.id!,
          _inputOf(atorva),
        );
        expect((await scheduleOf(atorva)).active, isFalse);
      });

      test('then no missed doses are logged for it', () async {
        final created = plan.plan.createdAt;
        await DoseMonitor.runDispatch(
          session,
          created.add(const Duration(days: 2)),
        );
        final s = await scheduleOf(atorva);
        final events = await DoseEvent.db.find(
          session,
          where: (t) => t.scheduleId.equals(s.id!),
        );
        expect(events, isEmpty);
      });

      test(
        'then undo turns reminders back on and keeps the Question',
        () async {
          final undone = await endpoints.schedule.undoDecline(
            patient,
            decline.id!,
          );
          expect(undone.undoneAt, isNotNull);
          expect((await scheduleOf(atorva)).active, isTrue);
          expect(await endpoints.schedule.declines(patient), isEmpty);
          final qs = await endpoints.questions.list(patient);
          expect(qs.map((q) => q.id), contains(decline.questionId));
          final rows = await AuditLog.db.find(session);
          expect(
            rows.map((r) => '${r.action}:${r.entity}'),
            containsAll(['write:med_decline', 'write:med_decline.undo']),
          );
        },
      );

      test('then nobody else can undo it', () async {
        await expectLater(
          endpoints.schedule.undoDecline(caregiver, decline.id!),
          throwsA(isA<AccessDeniedException>()),
        );
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

PlanItemInput _inputOf(PlanItemRow r) => PlanItemInput(
  itemKey: r.itemKey,
  action: r.action,
  name: r.name,
  ings: decodeList(r.ingsJson),
  strength: r.strength,
  form: r.form,
  sigRaw: r.sigRaw,
  src: r.src,
  conf: r.conf,
  classIds: decodeList(r.classIdsJson),
);
