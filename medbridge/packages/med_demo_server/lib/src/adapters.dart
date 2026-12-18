import 'dart:convert';

import 'package:med_core/med_core.dart' as core;
import 'package:medbridge_client/medbridge_client.dart';

// Line-for-line ports of medbridge_server/lib/src/core/adapters.dart. The
// server package cannot be compiled for the browser (it needs dart:io and
// Postgres), so the browser demo carries its own copy. Keep the two in step:
// a change to one is a change to both.

/// Decodes a JSON string list column.
List<String> decodeList(String json) => [
  for (final Object? v in jsonDecode(json) as List) '$v',
];

/// Encodes a string iterable as a JSON column (sorted for stable diffs).
String encodeList(Iterable<String> values) =>
    jsonEncode(values.toList()..sort());

/// JSON list that keeps the given order (slots are in day order).
String encodeOrdered(List<String> values) =>
    '[${values.map((v) => '"$v"').join(',')}]';

core.PlanAction _action(String name) => core.PlanAction.values.firstWhere(
  (a) => a.name == name,
  orElse: () => core.PlanAction.keep,
);

/// Adapter: stored row → med_core [core.PlanItem]. The sig is re-parsed
/// from `sigRaw` with the shipped rules, exactly as the server does.
core.PlanItem planItemToCore(PlanItemRow r) => core.PlanItem(
  id: r.itemKey,
  action: _action(r.action),
  name: r.name,
  rxcui: r.rxcui,
  ings: decodeList(r.ingsJson).toSet(),
  scd: r.scd,
  strength: core.Strength.tryParse(r.strength),
  form: core.DoseForm.parse('${r.form} ${r.name}'),
  sigRaw: r.sigRaw,
  sig: r.sigRaw.isEmpty
      ? null
      : core.parseSig(r.sigRaw, core.ShippedRules.sigRules),
  holdUntil: r.holdUntil,
  holdNote: r.holdNote,
  src: r.src,
  conf: r.conf,
  classIds: decodeList(r.classIdsJson).toSet(),
);

/// Adapter: client input → stored row.
PlanItemRow planItemRowFromInput(PlanItemInput i, int planId) {
  final sig = i.sigRaw.isEmpty
      ? null
      : core.parseSig(i.sigRaw, core.ShippedRules.sigRules);
  return PlanItemRow(
    planId: planId,
    itemKey: i.itemKey,
    action: _action(i.action).name,
    name: i.name,
    rxcui: i.rxcui,
    scd: i.scd,
    ingsJson: encodeList(i.ings.map((s) => s.toLowerCase())),
    strength: i.strength ?? '',
    form: i.form,
    route: sig?.route?.name,
    sigRaw: i.sigRaw,
    sigJson: sig == null ? null : jsonEncode(sig.toJson()),
    holdUntil: i.holdUntil,
    holdNote: i.holdNote,
    src: i.src,
    conf: i.conf,
    classIdsJson: encodeList(i.classIds),
  );
}

/// Adapter: plan + rows → med_core [core.Plan].
core.Plan planToCore(DischargePlan plan, List<PlanItemRow> rows) => core.Plan(
  id: '${plan.id}',
  items: [for (final r in rows) planItemToCore(r)],
  allergies: decodeList(plan.allergiesJson).toSet(),
  verified: plan.status == PlanStatus.verified,
);

/// Adapter: client scan input → med_core [core.Scan].
core.Scan scanToCore(ScanInput s) => core.Scan(
  ndc11: s.ndc11,
  rxcui: s.rxcui,
  scd: s.scd,
  name: s.name,
  ings: {for (final i in s.ings) i.toLowerCase()},
  strength: s.strength == null ? null : core.Strength.tryParse(s.strength!),
  form: core.DoseForm.parse('${s.form} ${s.name}'),
  sigRaw: s.sigRaw,
  sig: s.sigRaw.isEmpty
      ? null
      : core.parseSig(s.sigRaw, core.ShippedRules.sigRules),
  conf: s.conf,
  confirmed: s.confirmed,
  classIds: s.classIds.toSet(),
);

/// Adapter: med_core flags → transfer objects.
List<SafetyFlagDto> flagsToDto(List<core.SafetyFlag> flags) => [
  for (final f in flags)
    SafetyFlagDto(
      kind: f.kind.name,
      sev: f.sev.name,
      code: f.code,
      detail: f.detail,
    ),
];

/// Plain-language text of an auto-created Question (port of
/// `ScanService.autoQuestionText`).
String autoQuestionText(core.ReconResult r, String bottle) {
  final planMed = r.params['planMed'];
  final ddi = r.flags.where((f) => f.kind == core.SafetyKind.interaction);
  final allergy = r.flags.where((f) => f.kind == core.SafetyKind.allergy);
  if (allergy.isNotEmpty) {
    return 'Allergy alert: "$bottle" matches a listed allergy. '
        'What should I do with it?';
  }
  return switch (r.reasonCode) {
    'PLAN_STOP' => 'My care team stopped "$bottle". What should I do with it?',
    'OLD_STRENGTH_BOTTLE' =>
      'My dose of "$planMed" changed. Can I still use this bottle '
          '("$bottle")?',
    'SAME_CLASS_AS' =>
      '"$bottle" may do the same job as "$planMed". Should I take both?',
    'NOT_ON_PLAN' => '"$bottle" is not on my discharge plan. Should I take it?',
    'LOW_CONFIDENCE' =>
      'The app could not read "$bottle" clearly. Is it on my plan?',
    'SIG_UNSUPPORTED' =>
      'How exactly should I take "$planMed"? The directions are complex.',
    _ when ddi.isNotEmpty =>
      '"$bottle" may interact with another medicine (${ddi.first.detail}). '
          'Is it safe?',
    _ => 'Please check "$bottle" against my discharge plan.',
  };
}

/// The F12 auto Question, in the patient's voice (port of
/// `DeclineService.questionText`).
String declineQuestionText(String medName, String reason, String? note) {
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

/// The care team's answer to an F12 Question (port of
/// `DeclineService.answerText`).
String declineAnswerText(String response, String? note) {
  final extra = note == null ? '' : ' $note';
  return switch (response) {
    'keep_taking' => note ?? '',
    'agree_stop' =>
      'Your care team agreed you can stop this medicine. '
          'It is now marked Stopped on your plan.$extra',
    _ => 'Your care team has seen this.$extra',
  };
}
