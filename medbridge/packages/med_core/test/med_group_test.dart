import 'package:med_core/med_core.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

/// ATC classes of an ingredient in the shipped lexicon.
Set<String> _atc(String ingredient) => testLexicon.entries
    .firstWhere((e) => e.tty == 'IN' && e.name == ingredient)
    .atc4;

void main() {
  group('medGroupOf (F13)', () {
    test('golden-scenario medicines', () {
      expect(medGroupOf(_atc('losartan')), MedGroup.bloodPressure);
      expect(medGroupOf(_atc('lisinopril')), MedGroup.bloodPressure);
      expect(medGroupOf(_atc('metoprolol')), MedGroup.bloodPressure);
      expect(medGroupOf(_atc('atorvastatin')), MedGroup.cholesterol);
      expect(medGroupOf(_atc('metformin')), MedGroup.bloodSugar);
    });

    // One ingredient often carries the classes of combination products too;
    // the priority order must still give its everyday use.
    final cases = {
      'aspirin': MedGroup.bloodThinner, // B01AC + N02BA
      'warfarin': MedGroup.bloodThinner,
      'amlodipine': MedGroup.bloodPressure, // C08CA + C10BX
      'hydrochlorothiazide': MedGroup.bloodPressure, // C03AA + C09DX
      'furosemide': MedGroup.waterPills,
      'spironolactone': MedGroup.waterPills,
      'simvastatin': MedGroup.cholesterol, // C10AA + A10BH
      'glipizide': MedGroup.bloodSugar,
      'ibuprofen': MedGroup.pain, // M01AE + C01EB
      'acetaminophen': MedGroup.pain,
      'gabapentin': MedGroup.pain,
      'digoxin': MedGroup.heart,
      'isosorbide': MedGroup.heart,
      'albuterol': MedGroup.breathing,
      'budesonide': MedGroup.breathing, // R03BA + A07EA
      'amoxicillin': MedGroup.infection, // J01CA + A02BD
      'levothyroxine': MedGroup.thyroid,
      'prednisone': MedGroup.steroids, // H02AB + A07EA
      'sertraline': MedGroup.mood,
      'donepezil': MedGroup.nerves,
      'cetirizine': MedGroup.allergy,
      'alendronate': MedGroup.bones,
      'allopurinol': MedGroup.gout,
      'tamsulosin': MedGroup.bladder,
      'omeprazole': MedGroup.stomach,
      'ondansetron': MedGroup.stomach,
      'latanoprost': MedGroup.eyes,
      'methotrexate': MedGroup.immune, // L04AX + L01BA
      'tacrolimus': MedGroup.immune,
      'estradiol': MedGroup.hormones,
    };
    for (final MapEntry(key: drug, value: group) in cases.entries) {
      test('$drug → ${group.name}', () {
        expect(medGroupOf(_atc(drug)), group);
      });
    }

    test('no classes, or unknown ones, give other', () {
      expect(medGroupOf(const []), MedGroup.other);
      expect(medGroupOf(const ['V03AB']), MedGroup.other);
      expect(medGroupOf(const ['nonsense']), MedGroup.other);
    });

    test('case and spaces do not matter', () {
      expect(medGroupOf(const [' c10aa ']), MedGroup.cholesterol);
    });

    test('every group but other has a table row', () {
      final inTable = {for (final (g, _) in medGroupPrefixes) g};
      expect(inTable, {...MedGroup.values}..remove(MedGroup.other));
    });
  });
}
