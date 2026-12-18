import 'dart:convert';
import 'dart:io';

import 'package:med_demo_server/med_demo_server.dart';
import 'package:medbridge_client/medbridge_client.dart';
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as core_auth;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as idp;
import 'package:test/test.dart';

class _MemoryStorage implements DemoStorage {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String json) async => value = json;
  @override
  Future<void> clear() async => value = null;
}

class _MemoryAuthStorage implements idp.ClientAuthSuccessStorage {
  idp.AuthSuccess? value;
  @override
  Future<idp.AuthSuccess?> get() async => value;
  @override
  Future<void> set(idp.AuthSuccess? data) async => value = data;
}

/// Signs in through the same email one-time-code calls the SignInWidget
/// makes, and returns a client acting as [email].
Future<DemoClient> _signIn(DemoServer server, String email) async {
  final client = DemoClient(server);
  final session = idp.ClientAuthSessionManager(storage: _MemoryAuthStorage());
  core_auth.ClientAuthSessionManagerExtension(client).authSessionManager =
      session;
  final request = await client.emailIdp.startOtpLogin(email: email);
  final verified = await client.emailIdp.verifyOtpLoginCode(
    otpLoginRequestId: request,
    verificationCode: demoSignInCode,
  );
  final auth = verified.accountExists
      ? await client.emailIdp.finishOtpLogin(otpLoginToken: verified.token)
      : await client.emailIdp.finishOtpRegistration(
          otpLoginToken: verified.token,
        );
  await session.updateSignedInUser(auth);
  return client;
}

void main() {
  final lexicon = File('../med_core/assets/lexicon.tsv').readAsStringSync();
  late DemoServer server;
  late _MemoryStorage storage;

  setUp(() {
    storage = _MemoryStorage();
    server = DemoServer(storage, lexiconTsv: lexicon);
  });

  group('sign-in', () {
    test('a wrong code is rejected', () async {
      final client = DemoClient(server);
      final request = await client.emailIdp.startOtpLogin(
        email: 'rdoe@medbridge.test',
      );
      await expectLater(
        client.emailIdp.verifyOtpLoginCode(
          otpLoginRequestId: request,
          verificationCode: '000000',
        ),
        throwsA(isA<idp.EmailAccountRequestException>()),
      );
    });

    test('calls without signing in are refused', () async {
      await expectLater(
        DemoClient(server).patient.me(),
        throwsA(isA<AccessDeniedException>()),
      );
    });

    test('a seeded account signs in with its roles', () async {
      final c = await _signIn(server, 'pharmacist@medbridge.test');
      expect((await c.patient.me()).roles, ['pharmacist']);
    });

    test('a new email gets an empty account and can onboard', () async {
      final c = await _signIn(server, 'visitor@example.com');
      expect((await c.patient.me()).roles, isEmpty);
      final me = await c.patient.register('patient', 'Ana', 'es', 0);
      expect(me.patient?.firstName, 'Ana');
      expect(await c.plan.get(), isNull);
    });
  });

  // Mirrors medbridge_server/test/integration/golden_scenario_test.dart: the
  // browser demo must give the same results as the real server.
  group('the seeded B10 scenario matches the server', () {
    test('plan items and actions', () async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      final plan = (await c.plan.get())!;
      expect(plan.plan.status, PlanStatus.unverified);
      expect(plan.items.map((i) => '${i.action}:${i.itemKey}'), [
        'start:losartan',
        'change:metoprolol',
        'keep:atorvastatin',
        'hold:metformin',
        'stop:lisinopril',
      ]);
    });

    test('the 7 bottle results', () async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      final byName = {
        for (final e in await c.scan.history())
          e.scan.name: (e.recon.status, e.recon.reason, e.recon.sev),
      };
      expect(byName.values.toSet(), {
        ('stop', 'PLAN_STOP', 'red'),
        ('newMed', 'NEW_MED', 'info'),
        ('changed', 'OLD_STRENGTH_BOTTLE', 'red'),
        ('keep', 'MATCH', 'ok'),
        ('hold', 'PLAN_HOLD', 'amber'),
        ('duplicate', 'SAME_CLASS_AS:losartan', 'red'),
        ('unknown', 'NOT_ON_PLAN', 'amber'),
      });
      expect(byName, hasLength(7));
    });

    test('4 auto questions, 3 caregiver alerts, 3 reminders', () async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      final qs = await c.questions.list();
      expect(qs.where((q) => q.source == 'auto'), hasLength(4));
      expect(qs.every((q) => q.linkedReconId != null), isTrue);
      final alerts = await c.alerts.list();
      expect(alerts.where((a) => a.type == 'red_result'), hasLength(3));
      final active = [
        for (final v in await c.schedule.get())
          if (v.schedule.active) v.item.itemKey,
      ];
      expect(active, ['losartan', 'metoprolol', 'atorvastatin']);
    });
  });

  group('roles and links (A10)', () {
    test('linked users see R. in me()', () async {
      for (final email in [
        'caregiver@medbridge.test',
        'pharmacist@medbridge.test',
      ]) {
        final c = await _signIn(server, email);
        final me = await c.patient.me();
        expect(me.linkedPatients.map((p) => p.firstName), ['R.']);
      }
    });

    test('a caregiver cannot edit the plan', () async {
      final c = await _signIn(server, 'caregiver@medbridge.test');
      final id = (await c.patient.me()).linkedPatients.single.id;
      final item = (await c.plan.get(patientId: id))!.items.first;
      await expectLater(
        c.plan.editItem(item.id!, _inputOf(item)),
        throwsA(isA<AccessDeniedException>()),
      );
    });

    test('a clinician cannot verify; an unlinked one sees nobody', () async {
      final c = await _signIn(server, 'clinician@medbridge.test');
      final pt = (await c.dashboard.patients()).single;
      await expectLater(
        c.plan.verify(pt.planId!),
        throwsA(isA<AccessDeniedException>()),
      );
      final outsider = await _signIn(server, 'other@medbridge.test');
      await expectLater(
        outsider.dashboard.patients(),
        throwsA(isA<AccessDeniedException>()),
      );
      await expectLater(
        outsider.plan.get(patientId: pt.patientId),
        throwsA(isA<AccessDeniedException>()),
      );
    });

    test('pharmacist: 3 red, verify, answer; the patient sees it', () async {
      final ph = await _signIn(server, 'pharmacist@medbridge.test');
      final pt = (await ph.dashboard.patients()).single;
      expect(pt.redCount, 3);
      expect(pt.amberCount, 2);
      final verified = await ph.plan.verify(pt.planId!);
      expect(verified.plan.status, PlanStatus.verified);
      final q = (await ph.questions.list(patientId: pt.patientId)).first;
      await ph.questions.answer(q.id!, 'Set it aside; bring it Tuesday.');
      final me = await _signIn(server, 'rdoe@medbridge.test');
      final mine = await me.questions.list();
      expect(
        mine.firstWhere((x) => x.id == q.id).answer,
        'Set it aside; bring it Tuesday.',
      );
      expect((await me.plan.get())!.plan.status, PlanStatus.verified);
    });

    test('a caregiver question reaches the dashboard', () async {
      final cg = await _signIn(server, 'caregiver@medbridge.test');
      final id = (await cg.patient.me()).linkedPatients.single.id;
      final q = await cg.questions.add(
        'Can she take it with food?',
        patientId: id,
      );
      expect(q.source, 'caregiver');
      final ph = await _signIn(server, 'pharmacist@medbridge.test');
      final summary = await ph.dashboard.summary(id!);
      expect(summary.questions.map((q) => q.text), contains(q.text));
    });

    test('invite codes link J. Smith to a caregiver', () async {
      final cg = await _signIn(server, 'caregiver@medbridge.test');
      await cg.care.acceptInvite('care 2345');
      final names = (await cg.patient.me()).linkedPatients.map(
        (p) => p.firstName,
      );
      expect(names, ['J.', 'R.']);
      await expectLater(
        cg.care.acceptInvite('PHRM2345'),
        throwsA(isA<AccessDeniedException>()),
      );
    });
  });

  group('F12: "I don\'t plan to take this" matches the server', () {
    Future<(DemoClient, PlanItemRow)> declineAtorva() async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      final atorva = (await c.plan.get())!.items.firstWhere(
        (i) => i.itemKey == 'atorvastatin',
      );
      return (c, atorva);
    }

    test('a decline asks the care team, alerts, and stops reminders', () async {
      final (c, atorva) = await declineAtorva();
      final d = await c.schedule.decline(
        atorva.id!,
        'side_effects',
        note: ' muscle aches ',
      );
      expect(
        (d.reason, d.note, d.undoneAt),
        ('side_effects', 'muscle aches', null),
      );
      final q = (await c.questions.list()).firstWhere(
        (q) => q.id == d.questionId,
      );
      expect(q.text, contains('atorvastatin'));
      expect(q.text, contains('side effects'));
      final alert = (await c.alerts.list()).singleWhere(
        (a) => a.type == 'med_declined',
      );
      expect(alert.sev, 'amber');
      final active = [
        for (final v in await c.schedule.get())
          if (v.schedule.active) v.item.itemKey,
      ];
      expect(active, ['losartan', 'metoprolol']);
      final again = await c.schedule.decline(atorva.id!, 'cost');
      expect(again.id, d.id);
      final plan = (await c.plan.get())!;
      expect(plan.items.firstWhere((i) => i.id == atorva.id).action, 'keep');
    });

    test('only the patient can decline; stopped items are refused', () async {
      final (c, atorva) = await declineAtorva();
      final caregiver = await _signIn(server, 'caregiver@medbridge.test');
      await expectLater(
        caregiver.schedule.decline(atorva.id!, 'cost'),
        throwsA(isA<AccessDeniedException>()),
      );
      final lisinopril = (await c.plan.get())!.items.firstWhere(
        (i) => i.itemKey == 'lisinopril',
      );
      await expectLater(
        c.schedule.decline(lisinopril.id!, 'cost'),
        throwsA(isA<AccessDeniedException>()),
      );
      await expectLater(
        c.schedule.decline(atorva.id!, 'because'),
        throwsA(isA<AccessDeniedException>()),
      );
    });

    test('the dashboard sees it; a pharmacist edit keeps it off', () async {
      final (c, atorva) = await declineAtorva();
      await c.schedule.decline(atorva.id!, 'cost');
      final ph = await _signIn(server, 'pharmacist@medbridge.test');
      final pts = await ph.dashboard.patients();
      final rdoe = pts.firstWhere((p) => p.firstName == 'R.');
      expect(rdoe.declinedCount, 1);
      final summary = await ph.dashboard.summary(rdoe.patientId);
      expect(summary.declines.map((d) => d.planItemId), [atorva.id]);
      await ph.plan.editItem(atorva.id!, _fullInputOf(atorva));
      final s = (await c.schedule.get()).firstWhere(
        (v) => v.item.id == atorva.id,
      );
      expect(s.schedule.active, isFalse);
    });

    test('undo turns reminders back on and keeps the question', () async {
      final (c, atorva) = await declineAtorva();
      final d = await c.schedule.decline(atorva.id!, 'not_needed');
      final undone = await c.schedule.undoDecline(d.id!);
      expect(undone.undoneAt, isNotNull);
      expect(await c.schedule.declines(), isEmpty);
      final s = (await c.schedule.get()).firstWhere(
        (v) => v.item.id == atorva.id,
      );
      expect(s.schedule.active, isTrue);
      expect(
        (await c.questions.list()).map((q) => q.id),
        contains(d.questionId),
      );
    });
  });

  group('F12 care-team response matches the server', () {
    test('keep taking: reason required, answered, decline stands', () async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      final atorva = (await c.plan.get())!.items.firstWhere(
        (i) => i.itemKey == 'atorvastatin',
      );
      final d = await c.schedule.decline(atorva.id!, 'not_needed');
      final clin = await _signIn(server, 'clinician@medbridge.test');
      await expectLater(
        clin.dashboard.respondDecline(d.id!, 'keep_taking', note: ' '),
        throwsA(isA<AccessDeniedException>()),
      );
      await expectLater(
        clin.dashboard.respondDecline(d.id!, 'agree_stop'),
        throwsA(isA<AccessDeniedException>()),
      );
      final r = await clin.dashboard.respondDecline(
        d.id!,
        'keep_taking',
        note: 'It protects your heart.',
      );
      expect((r.response, r.closedAt), ('keep_taking', null));
      final q = (await c.questions.list()).firstWhere(
        (q) => q.id == d.questionId,
      );
      expect(q.answer, 'It protects your heart.');
      final mine = await c.schedule.declines();
      expect(mine.single.response, 'keep_taking');
      final ph = await _signIn(server, 'pharmacist@medbridge.test');
      final rdoe = (await ph.dashboard.patients()).firstWhere(
        (p) => p.firstName == 'R.',
      );
      expect(rdoe.declinedCount, 0);
    });

    test('agree to stop: plan says Stop and the decline closes', () async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      final losartan = (await c.plan.get())!.items.firstWhere(
        (i) => i.itemKey == 'losartan',
      );
      final d = await c.schedule.decline(losartan.id!, 'side_effects');
      final ph = await _signIn(server, 'pharmacist@medbridge.test');
      final r = await ph.dashboard.respondDecline(d.id!, 'agree_stop');
      expect(r.closedAt, isNotNull);
      final plan = (await c.plan.get())!;
      expect(plan.items.firstWhere((i) => i.id == losartan.id).action, 'stop');
      expect(await c.schedule.declines(), isEmpty);
      await expectLater(
        ph.dashboard.respondDecline(d.id!, 'contacted'),
        throwsA(isA<AccessDeniedException>()),
      );
      final q = (await c.questions.list()).firstWhere(
        (q) => q.id == d.questionId,
      );
      expect(q.answer, startsWith('Your care team agreed you can stop'));
    });
  });

  group('storage', () {
    test('data survives a reload, and reset re-seeds', () async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      await c.questions.add('Keep me');
      final reloaded = DemoServer(storage, lexiconTsv: lexicon);
      final again = await _signIn(reloaded, 'rdoe@medbridge.test');
      expect(
        (await again.questions.list()).map((q) => q.text),
        contains('Keep me'),
      );
      await reloaded.reset();
      expect(storage.value, isNull);
      final fresh = await _signIn(reloaded, 'rdoe@medbridge.test');
      expect(
        (await fresh.questions.list()).map((q) => q.text),
        isNot(contains('Keep me')),
      );
    });

    test('a scan submitted in the browser is reconciled', () async {
      final c = await _signIn(server, 'rdoe@medbridge.test');
      final outcome = await c.scan.submit(
        ScanInput(
          name: 'lisinopril 10 mg',
          ings: ['lisinopril'],
          strength: '10 mg',
          form: 'lisinopril 10 mg tablet',
          sigRaw: 'Take 1 tablet by mouth daily',
          conf: 0.95,
          confirmed: true,
          classIds: [],
          ocrText: 'lisinopril 10 mg tablet',
        ),
      );
      expect((outcome.status, outcome.sev), ('stop', 'red'));
      expect(outcome.questionId, isNotNull);
    });
  });
}

PlanItemInput _inputOf(PlanItemRow r) => PlanItemInput(
  itemKey: r.itemKey,
  action: r.action,
  name: r.name,
  ings: const [],
  form: r.form,
  sigRaw: r.sigRaw,
  src: r.src,
  conf: r.conf,
  classIds: const [],
);

PlanItemInput _fullInputOf(PlanItemRow r) => PlanItemInput(
  itemKey: r.itemKey,
  action: r.action,
  name: r.name,
  ings: [for (final Object? i in jsonDecode(r.ingsJson) as List) '$i'],
  strength: r.strength,
  form: r.form,
  sigRaw: r.sigRaw,
  src: r.src,
  conf: r.conf,
  classIds: [for (final Object? i in jsonDecode(r.classIdsJson) as List) '$i'],
);
