import 'package:medbridge_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'support/scenario.dart';
import 'test_tools/serverpod_test_tools.dart';

/// F12 care-team response: Ask to keep taking / Agree to stop / Mark as
/// contacted. Only "Agree to stop" changes the plan, and only a pharmacist
/// can do it; the care team can never undo the patient's decline itself.
void main() {
  withServerpod(
    'Given R. Doe declines two medicines and the care team responds',
    (sb, endpoints) {
      final session = sb.build();
      late TestSessionBuilder patient, caregiver, pharmacist, clinician;
      late PlanView plan;
      late PlanItemRow atorva, losartan;
      late MedDecline atorvaDecline, losartanDecline;

      Future<bool> scheduleActive(PlanItemRow item) async =>
          (await DoseSchedule.db.findFirstRow(
            session,
            where: (t) => t.planItemId.equals(item.id!),
          ))!.active;

      Future<Question> questionOf(MedDecline d) async =>
          (await Question.db.findById(session, d.questionId!))!;

      setUpAll(() async {
        patient = as(sb, await createUser(session, {}));
        caregiver = as(sb, await createUser(session, {}));
        pharmacist = as(sb, await createUser(session, {'pharmacist'}));
        clinician = as(sb, await createUser(session, {'clinician'}));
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
        for (final (user, role) in [
          (caregiver, CareRole.caregiver),
          (pharmacist, CareRole.pharmacist),
          (clinician, CareRole.clinician),
        ]) {
          final invite = await endpoints.care.createInvite(patient, role);
          await endpoints.care.acceptInvite(user, invite.inviteCode);
        }
        atorva = plan.items.firstWhere((i) => i.itemKey == 'atorvastatin');
        losartan = plan.items.firstWhere((i) => i.itemKey == 'losartan');
        atorvaDecline = await endpoints.schedule.decline(
          patient,
          atorva.id!,
          'not_needed',
        );
        losartanDecline = await endpoints.schedule.decline(
          patient,
          losartan.id!,
          'side_effects',
          note: 'dizzy',
        );
      });

      test('then both wait for a response on the patient list', () async {
        final pts = await endpoints.dashboard.patients(pharmacist);
        expect(pts.single.declinedCount, 2);
      });

      test('then "keep taking" needs a reason', () async {
        await expectLater(
          endpoints.dashboard.respondDecline(
            clinician,
            atorvaDecline.id!,
            'keep_taking',
            note: '   ',
          ),
          throwsA(isA<AccessDeniedException>()),
        );
      });

      test(
        'then a caregiver cannot respond, nor a clinician agree to stop',
        () async {
          await expectLater(
            endpoints.dashboard.respondDecline(
              caregiver,
              atorvaDecline.id!,
              'contacted',
            ),
            throwsA(isA<AccessDeniedException>()),
          );
          await expectLater(
            endpoints.dashboard.respondDecline(
              clinician,
              atorvaDecline.id!,
              'agree_stop',
            ),
            throwsA(isA<AccessDeniedException>()),
          );
          final row = await MedDecline.db.findById(session, atorvaDecline.id!);
          expect(row!.response, isNull);
          final item = await PlanItemRow.db.findById(session, atorva.id!);
          expect(item!.action, 'keep');
        },
      );

      test(
        'then a clinician asks to keep taking: answered, decline stands',
        () async {
          final r = await endpoints.dashboard.respondDecline(
            clinician,
            atorvaDecline.id!,
            'keep_taking',
            note: 'It protects your heart. Let us talk Tuesday.',
          );
          expect(r.response, 'keep_taking');
          expect(
            r.responseNote,
            'It protects your heart. Let us talk Tuesday.',
          );
          expect(r.undoneAt, isNull);
          expect(r.closedAt, isNull);
          final q = await questionOf(atorvaDecline);
          expect(q.status, QuestionStatus.answered);
          expect(q.answer, 'It protects your heart. Let us talk Tuesday.');
          // The care team only asks: reminders stay off until the patient agrees.
          expect(await scheduleActive(atorva), isFalse);
          final mine = await endpoints.schedule.declines(patient);
          expect(
            mine.firstWhere((d) => d.id == atorvaDecline.id).response,
            'keep_taking',
          );
          final pts = await endpoints.dashboard.patients(pharmacist);
          expect(pts.single.declinedCount, 1);
        },
      );

      test('then the latest response wins ("contacted")', () async {
        final r = await endpoints.dashboard.respondDecline(
          pharmacist,
          atorvaDecline.id!,
          'contacted',
          note: 'Called; will think about it.',
        );
        expect(r.response, 'contacted');
        final q = await questionOf(atorvaDecline);
        expect(
          q.answer,
          'Your care team has seen this. Called; will think about it.',
        );
      });

      test(
        'then a pharmacist agrees to stop: plan says Stop, decline closed',
        () async {
          final r = await endpoints.dashboard.respondDecline(
            pharmacist,
            losartanDecline.id!,
            'agree_stop',
          );
          expect(r.response, 'agree_stop');
          expect(r.closedAt, isNotNull);
          final now = await endpoints.plan.get(patient);
          expect(
            now!.items.firstWhere((i) => i.id == losartan.id).action,
            'stop',
          );
          expect(await scheduleActive(losartan), isFalse);
          final standing = await endpoints.schedule.declines(patient);
          expect(standing.map((d) => d.id), [atorvaDecline.id]);
          final q = await questionOf(losartanDecline);
          expect(q.answer, startsWith('Your care team agreed you can stop'));
        },
      );

      test('then a closed decline takes no more responses or undo', () async {
        await expectLater(
          endpoints.dashboard.respondDecline(
            pharmacist,
            losartanDecline.id!,
            'contacted',
          ),
          throwsA(isA<AccessDeniedException>()),
        );
        final undo = await endpoints.schedule.undoDecline(
          patient,
          losartanDecline.id!,
        );
        expect(undo.undoneAt, isNull);
        expect(await scheduleActive(losartan), isFalse);
      });

      test('then the patient accepts "keep taking" by undoing', () async {
        await endpoints.schedule.undoDecline(patient, atorvaDecline.id!);
        expect(await scheduleActive(atorva), isTrue);
        expect(await endpoints.schedule.declines(patient), isEmpty);
        final rows = await AuditLog.db.find(session);
        expect(
          rows.map((r) => '${r.action}:${r.entity}'),
          contains('write:med_decline.respond'),
        );
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
