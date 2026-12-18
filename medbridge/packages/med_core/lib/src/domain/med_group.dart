/// What a medicine is commonly used for, in plain words (F13).
///
/// Display only: groups never feed reconciliation, safety checks or doses.
/// The enum order is the order groups are shown in.
enum MedGroup {
  /// Blood pressure (ATC C02, C07, C08, C09).
  bloodPressure,

  /// Heart (C01).
  heart,

  /// Water pills (C03).
  waterPills,

  /// Cholesterol (C10).
  cholesterol,

  /// Blood sugar / diabetes (A10).
  bloodSugar,

  /// Blood thinners (B01).
  bloodThinner,

  /// Pain (N02, M01).
  pain,

  /// Breathing (R03).
  breathing,

  /// Infections (J01, J02, J04, J05).
  infection,

  /// Thyroid (H03).
  thyroid,

  /// Steroids (H02).
  steroids,

  /// Mood, worry and sleep (N05, N06A).
  mood,

  /// Brain and nerves (N03, N04, N06D).
  nerves,

  /// Allergies (R06).
  allergy,

  /// Vitamins and minerals (A11, A12, B03).
  vitamins,

  /// Bones (M05).
  bones,

  /// Gout (M04).
  gout,

  /// Bladder and prostate (G04).
  bladder,

  /// Hormones (G03).
  hormones,

  /// Immune system (L04).
  immune,

  /// Stomach and bowels (A02, A03, A04, A06, A07).
  stomach,

  /// Eyes (S01).
  eyes,

  /// Skin (D).
  skin,

  /// No known class, or a class not in the table.
  other,
}

/// ATC prefixes per group, **highest priority first**.
///
/// One ingredient often carries several ATC classes, including classes of
/// combination products it appears in. The first row with a matching prefix
/// wins, so the order settles those cases:
/// - aspirin (B01AC, N02BA) → blood thinner, not pain;
/// - amlodipine (C08CA, C10BX) → blood pressure, not cholesterol;
/// - simvastatin (C10AA, A10BH) → cholesterol, not blood sugar;
/// - ibuprofen (M01AE, C01EB) → pain, not heart;
/// - prednisone (H02AB, A07EA), budesonide (R03BA, A07EA) and amoxicillin
///   (J01CA, A02BD) → not stomach;
/// - methotrexate (L04AX, L01BA) → immune system. Cancer classes (L01) are
///   left as other on purpose: the same medicine is often used for something
///   else, and a wrong "cancer" label would frighten the patient.
const List<(MedGroup, List<String>)> medGroupPrefixes = [
  (MedGroup.bloodThinner, ['B01']),
  (MedGroup.bloodPressure, ['C02', 'C07', 'C08', 'C09']),
  (MedGroup.waterPills, ['C03']),
  (MedGroup.cholesterol, ['C10']),
  (MedGroup.bloodSugar, ['A10']),
  (MedGroup.thyroid, ['H03']),
  (MedGroup.breathing, ['R03']),
  (MedGroup.infection, ['J01', 'J02', 'J04', 'J05']),
  (MedGroup.pain, ['N02', 'M01']),
  (MedGroup.heart, ['C01']),
  (MedGroup.steroids, ['H02']),
  (MedGroup.mood, ['N05', 'N06A']),
  (MedGroup.nerves, ['N03', 'N04', 'N06D']),
  (MedGroup.allergy, ['R06']),
  (MedGroup.vitamins, ['A11', 'A12', 'B03']),
  (MedGroup.bones, ['M05']),
  (MedGroup.gout, ['M04']),
  (MedGroup.immune, ['L04']),
  (MedGroup.hormones, ['G03']),
  (MedGroup.bladder, ['G04']),
  (MedGroup.stomach, ['A02', 'A03', 'A04', 'A06', 'A07']),
  (MedGroup.eyes, ['S01']),
  (MedGroup.skin, ['D']),
];

/// The plain-language group for a medicine with these ATC class ids.
/// Unknown or missing classes give [MedGroup.other].
MedGroup medGroupOf(Iterable<String> classIds) {
  final ids = [for (final c in classIds) c.trim().toUpperCase()];
  for (final (group, prefixes) in medGroupPrefixes) {
    if (ids.any((id) => prefixes.any(id.startsWith))) return group;
  }
  return MedGroup.other;
}
