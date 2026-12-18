import 'package:material_ui/material_ui.dart';
import 'package:med_core/med_core.dart';
import 'package:med_ui/src/l10n_gen/med_localizations.dart';

/// Medicine group (F13) → glyph and plain-language label.
extension MedGroupView on MedGroup {
  /// A glyph for the group header; the label always goes with it.
  IconData get icon => switch (this) {
    MedGroup.bloodPressure => Icons.monitor_heart_outlined,
    MedGroup.heart => Icons.favorite_border,
    MedGroup.waterPills => Icons.water_drop_outlined,
    MedGroup.cholesterol => Icons.bubble_chart_outlined,
    MedGroup.bloodSugar => Icons.bloodtype_outlined,
    MedGroup.bloodThinner => Icons.opacity,
    MedGroup.pain => Icons.healing_outlined,
    MedGroup.breathing => Icons.air,
    MedGroup.infection => Icons.coronavirus_outlined,
    MedGroup.thyroid => Icons.science_outlined,
    MedGroup.steroids => Icons.local_fire_department_outlined,
    MedGroup.mood => Icons.bedtime_outlined,
    MedGroup.nerves => Icons.psychology_outlined,
    MedGroup.allergy => Icons.local_florist_outlined,
    MedGroup.vitamins => Icons.eco_outlined,
    MedGroup.bones => Icons.accessibility_new,
    MedGroup.gout => Icons.directions_walk,
    MedGroup.bladder => Icons.wc_outlined,
    MedGroup.hormones => Icons.balance_outlined,
    MedGroup.immune => Icons.shield_outlined,
    MedGroup.stomach => Icons.restaurant_outlined,
    MedGroup.eyes => Icons.visibility_outlined,
    MedGroup.skin => Icons.back_hand_outlined,
    MedGroup.other => Icons.medication_outlined,
  };

  /// The plain-language label ("Blood pressure", "Cholesterol").
  String label(MedL10n l) => switch (this) {
    MedGroup.bloodPressure => l.groupBloodPressure,
    MedGroup.heart => l.groupHeart,
    MedGroup.waterPills => l.groupWaterPills,
    MedGroup.cholesterol => l.groupCholesterol,
    MedGroup.bloodSugar => l.groupBloodSugar,
    MedGroup.bloodThinner => l.groupBloodThinner,
    MedGroup.pain => l.groupPain,
    MedGroup.breathing => l.groupBreathing,
    MedGroup.infection => l.groupInfection,
    MedGroup.thyroid => l.groupThyroid,
    MedGroup.steroids => l.groupSteroids,
    MedGroup.mood => l.groupMood,
    MedGroup.nerves => l.groupNerves,
    MedGroup.allergy => l.groupAllergy,
    MedGroup.vitamins => l.groupVitamins,
    MedGroup.bones => l.groupBones,
    MedGroup.gout => l.groupGout,
    MedGroup.bladder => l.groupBladder,
    MedGroup.hormones => l.groupHormones,
    MedGroup.immune => l.groupImmune,
    MedGroup.stomach => l.groupStomach,
    MedGroup.eyes => l.groupEyes,
    MedGroup.skin => l.groupSkin,
    MedGroup.other => l.groupOther,
  };
}
