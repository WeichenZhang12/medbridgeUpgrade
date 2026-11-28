import 'dart:convert';

import 'package:med_core/med_core.dart' as core;
import 'package:medbridge_client/medbridge_client.dart';

List<String> _list(String json) => [
  for (final v in (jsonDecode(json) as List)) '$v',
];

/// The fields a pharmacist may change on an extracted plan item.
///
/// The medicine name is deliberately not editable: changing it would leave
/// the stored ingredients, RxCUI and drug classes describing the old drug,
/// and reconciliation would silently compare against the wrong medicine.
class PlanItemEdit {
  const PlanItemEdit({
    required this.action,
    required this.strength,
    required this.sigRaw,
    this.holdNote,
  });

  final String action;
  final String strength;
  final String sigRaw;
  final String? holdNote;
}

/// Why an edit cannot be saved, or `null` when it is valid.
enum PlanEditProblem { strengthUnreadable }

PlanEditProblem? validateEdit(PlanItemEdit e) {
  final s = e.strength.trim();
  if (s.isNotEmpty && core.Strength.tryParse(s) == null) {
    return PlanEditProblem.strengthUnreadable;
  }
  return null;
}

/// Builds the server payload for an edited row.
///
/// If the strength changed, the exact-product code (SCD) is cleared so the
/// reconciler falls back to comparing strength + form; a stale SCD would
/// otherwise keep matching the old strength. A pharmacist-edited item counts
/// as human-confirmed (confidence 1.0).
PlanItemInput editedInput(PlanItemRow row, PlanItemEdit e) {
  final strength = e.strength.trim();
  final strengthChanged = strength != row.strength.trim();
  final changed =
      strengthChanged ||
      e.action != row.action ||
      e.sigRaw.trim() != row.sigRaw.trim() ||
      (e.holdNote ?? '') != (row.holdNote ?? '');
  return PlanItemInput(
    itemKey: row.itemKey,
    action: e.action,
    name: row.name,
    rxcui: row.rxcui,
    scd: strengthChanged ? null : row.scd,
    ings: _list(row.ingsJson),
    strength: strength.isEmpty ? null : strength,
    form: row.form,
    sigRaw: e.sigRaw.trim(),
    holdUntil: e.action == 'hold' ? row.holdUntil : null,
    holdNote: e.action == 'hold' ? e.holdNote?.trim() : null,
    src: row.src,
    conf: changed ? 1.0 : row.conf,
    classIds: _list(row.classIdsJson),
  );
}
