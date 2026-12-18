import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:med_core/med_core.dart' as core;
import 'package:medbridge_client/medbridge_client.dart';

import '../../core/providers.dart';
import '../../data/adapters.dart';

/// Ingredient name → its ATC classes from the shipped lexicon, or `null`
/// while the lexicon loads (or if it can't). Used only when a plan row was
/// saved without classes, e.g. one a pharmacist typed on the dashboard.
final ingredientClassesProvider = Provider<Map<String, Set<String>>?>((ref) {
  final lx = ref.watch(lexiconProvider).value;
  if (lx == null) return null;
  return {
    for (final e in lx.entries)
      if (e.tty == 'IN' && e.atc4.isNotEmpty) e.name: e.atc4,
  };
});

/// The plain-language group (F13) of one plan row.
core.MedGroup groupOfItem(
  PlanItemRow item,
  Map<String, Set<String>>? ingredientClasses,
) {
  final c = itemToCore(item);
  if (c.classIds.isNotEmpty) return core.medGroupOf(c.classIds);
  return core.medGroupOf({
    for (final i in c.ings) ...?ingredientClasses?[i.toLowerCase()],
  });
}

/// My meds layout (F13): red items first in their own list (A13.2 #2), then
/// the rest by group in [core.MedGroup] order. Plan order is kept inside each
/// list; empty groups are left out.
({List<PlanItemRow> attention, List<(core.MedGroup, List<PlanItemRow>)> groups})
groupPlanItems(
  List<PlanItemRow> items, {
  required bool Function(PlanItemRow) isRed,
  required core.MedGroup Function(PlanItemRow) groupOf,
}) {
  final attention = <PlanItemRow>[];
  final byGroup = <core.MedGroup, List<PlanItemRow>>{};
  for (final i in items) {
    if (isRed(i)) {
      attention.add(i);
    } else {
      (byGroup[groupOf(i)] ??= []).add(i);
    }
  }
  return (
    attention: attention,
    groups: [
      for (final g in core.MedGroup.values)
        if (byGroup[g] case final list?) (g, list),
    ],
  );
}
