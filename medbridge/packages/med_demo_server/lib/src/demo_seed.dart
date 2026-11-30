import 'package:med_core/med_core.dart' as core;
import 'package:med_demo_server/src/adapters.dart';
import 'package:med_demo_server/src/demo_db.dart';
import 'package:med_demo_server/src/demo_server.dart';
import 'package:medbridge_client/medbridge_client.dart';

// Port of medbridge_server/lib/src/seed/seeder.dart with `--with-scans`,
// which is what `tool/dev.sh` runs. All data is synthetic.

/// Demo accounts: email → (first name, roles).
const seedAccounts = {
  'rdoe@medbridge.test': ('R.', <String>{'patient'}),
  'jsmith@medbridge.test': ('J.', <String>{'patient'}),
  'caregiver@medbridge.test': ('Sam', <String>{'caregiver'}),
  'pharmacist@medbridge.test': ('Pat', <String>{'pharmacist'}),
  'clinician@medbridge.test': ('Casey', <String>{'clinician'}),
  'pcp@medbridge.test': ('Dr. Lee', <String>{'pcp'}),
  'admin@medbridge.test': ('Admin', <String>{'admin'}),
};

/// The B10 discharge summary, as OCR lines. Synthetic.
const rDoeAvs = [
  'Carle Foundation Hospital - After Visit Summary',
  'Patient: R. Doe   Age: 78',
  'Allergies: Penicillin',
  'START taking these medications',
  'losartan 50 mg tablet',
  'Take 1 tab PO daily',
  'Commonly known as: Cozaar',
  'CHANGE how you take these medications',
  'metoprolol succinate ER 25 mg tablet',
  'Take 1 tab PO daily',
  'CONTINUE taking these medications',
  'atorvastatin 40 mg tablet',
  'Take 1 tab PO QHS',
  'HOLD these medications',
  'metformin 500 mg tablet',
  'Take 1 tab PO BID',
  'until follow-up',
  'STOP taking these medications',
  'lisinopril 10 mg tablet',
  'Follow-up appointments',
];

/// The B10 bottles as (label drug line, label sig).
const rDoeBottles = [
  ('lisinopril 10 mg tablet', 'Take 1 tablet by mouth daily'),
  ('losartan potassium 50 mg tab', 'Take 1 tablet by mouth daily'),
  ('metoprolol succ ER 50 mg tab', 'Take 1 tablet by mouth daily'),
  ('atorvastatin 40 mg tablet', 'Take 1 tablet by mouth at bedtime'),
  ('metformin HCl 500 mg tablet', 'Take 1 tablet by mouth twice daily'),
  ('benazepril 20 mg tablet', 'Take 1 tablet by mouth daily'),
  ('omeprazole DR 20 mg capsule', 'Take 1 capsule by mouth daily'),
];

/// Documented invite codes: (code, role, patient email).
const List<(String, CareRole, String)> seedInvites = [
  ('CARE2345', CareRole.caregiver, 'jsmith@medbridge.test'),
  ('PHRM2345', CareRole.pharmacist, 'jsmith@medbridge.test'),
  ('DCTR2345', CareRole.clinician, 'jsmith@medbridge.test'),
  ('PCPD2345', CareRole.pcp, 'jsmith@medbridge.test'),
  ('RDCG2345', CareRole.caregiver, 'rdoe@medbridge.test'),
];

/// J. Smith (71), no care team yet; includes warfarin (high-risk).
const jSmithAvs = [
  'After Visit Summary',
  'Allergies: Sulfa',
  'START taking these medications',
  'lisinopril 10 mg tablet',
  'Take 1 tab PO daily',
  'CONTINUE taking these medications',
  'warfarin 5 mg tablet',
  'Take 1 tab PO QPM',
  'metformin 500 mg tablet',
  'Take 1 tab PO BID PC',
  'STOP taking these medications',
  'simvastatin 20 mg tablet',
  'Follow-up appointments',
];

/// A fresh database with every role, two synthetic patients, R. Doe's
/// care team and seven bottle scans, and the test invite codes.
DemoDb seedDemoDb(core.Lexicon lexicon) {
  final db = DemoDb();
  final ids = <String, UuidValue>{};
  for (final e in seedAccounts.entries) {
    final user = DemoUser(
      id: DemoServer.randomUuid(),
      email: e.key,
      roles: {...e.value.$2},
    );
    db.users.add(user);
    ids[e.key] = user.id;
  }
  final rDoe = _patient(
    db,
    ids['rdoe@medbridge.test']!,
    name: 'R.',
    age: 78,
    allergies: {'penicillin', 'penicillins'},
  );
  final rDoePlan = _seedPlan(db, rDoe, lexicon, rDoeAvs);
  for (final (email, role) in [
    ('caregiver@medbridge.test', CareRole.caregiver),
    ('pharmacist@medbridge.test', CareRole.pharmacist),
    ('clinician@medbridge.test', CareRole.clinician),
    ('pcp@medbridge.test', CareRole.pcp),
  ]) {
    db.links.add(
      CareLink(
        id: db.newId(),
        patientId: rDoe.id!,
        userId: ids[email],
        role: role,
        status: LinkStatus.active,
        inviteCode: 'SEED${role.name.toUpperCase()}',
      ),
    );
  }
  final ctx = planToCore(rDoePlan.plan, rDoePlan.items);
  for (final (drug, sig) in rDoeBottles) {
    submitScanFor(db, rDoe, _scan(drug, sig, lexicon, ctx));
  }
  final jSmith = _patient(
    db,
    ids['jsmith@medbridge.test']!,
    name: 'J.',
    age: 71,
    allergies: {'sulfa'},
  );
  _seedPlan(db, jSmith, lexicon, jSmithAvs);
  final patients = {
    'rdoe@medbridge.test': rDoe,
    'jsmith@medbridge.test': jSmith,
  };
  for (final (code, role, email) in seedInvites) {
    db.links.add(
      CareLink(
        id: db.newId(),
        patientId: patients[email]!.id!,
        role: role,
        inviteCode: code,
      ),
    );
  }
  return db;
}

Patient _patient(
  DemoDb db,
  UuidValue userId, {
  required String name,
  required int age,
  required Set<String> allergies,
}) {
  final p = Patient(
    id: db.newId(),
    userId: userId,
    firstName: name,
    birthYear: DateTime.now().year - age,
    // The visitor's own time zone, so reminder times read naturally.
    utcOffsetMin: DateTime.now().timeZoneOffset.inMinutes,
    allergiesJson: encodeList(allergies),
  );
  db.patients.add(p);
  return p;
}

PlanView _seedPlan(
  DemoDb db,
  Patient patient,
  core.Lexicon lexicon,
  List<String> avs,
) {
  final draft = core.parseAvs(
    [for (final l in avs) core.OcrLine(l)],
    lexicon,
    core.ShippedRules.avsRules,
    core.ShippedRules.sigRules,
    core.ShippedRules.ruleSet.config,
  );
  final plan = DischargePlan(
    id: db.newId(),
    patientId: patient.id!,
    status: PlanStatus.unverified,
    allergiesJson: encodeList(draft.allergies),
    dischargeDate: DateTime.now().toUtc(),
  );
  db.plans.add(plan);
  final rows = [
    for (final i in draft.items)
      planItemRowFromInput(
        PlanItemInput(
          itemKey: i.ings.first,
          action: i.action.name,
          name: i.name,
          rxcui: i.rxcui,
          ings: i.ings.toList(),
          strength: i.strength?.display,
          form: i.name,
          sigRaw: i.sigRaw,
          holdUntil: i.holdUntil,
          holdNote: i.holdNote,
          src: i.src,
          conf: i.conf,
          classIds: i.classIds.toList(),
        ),
        plan.id!,
      ).copyWith(id: db.newId()),
  ];
  db.items.addAll(rows);
  final view = PlanView(plan: plan, items: rows);
  syncSchedules(db, view);
  return view;
}

ScanInput _scan(String drug, String sig, core.Lexicon lx, core.Plan ctx) {
  final d = core.parseLabel(
    [
      core.OcrFrame([core.OcrLine(drug), core.OcrLine(sig)]),
      core.OcrFrame([core.OcrLine(drug), core.OcrLine(sig)]),
    ],
    lx,
    ctx,
    core.ShippedRules.ruleSet,
    core.ShippedRules.sigRules,
  );
  return ScanInput(
    rxcui: d.rxcui,
    name: '${d.name} ${d.strength?.display ?? ''}'.trim(),
    ings: d.ings.toList(),
    strength: d.strength?.display,
    form: drug,
    sigRaw: d.sigRaw,
    conf: d.conf,
    confirmed: true,
    classIds: d.classIds.toList(),
    ocrText: d.lines.join('\n'),
  );
}
